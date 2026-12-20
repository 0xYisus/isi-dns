/** Minimal DNS-over-HTTPS client (A records) for filter decisions. */

function encodeName(hostname) {
  const labels = hostname.replace(/\.$/, "").split(".").filter(Boolean);
  const parts = [];
  for (const label of labels) {
    const bytes = new TextEncoder().encode(label);
    if (bytes.length > 63) throw new Error("label too long");
    parts.push(bytes.length, ...bytes);
  }
  parts.push(0);
  return Uint8Array.from(parts);
}

/** Build a DNS query message for hostname A record. */
export function buildDnsQuery(hostname, id = 0x1a1d) {
  const header = new Uint8Array([
    (id >> 8) & 0xff,
    id & 0xff,
    0x01, // RD
    0x00,
    0x00,
    0x01, // QDCOUNT
    0x00,
    0x00,
    0x00,
    0x00,
    0x00,
    0x00,
  ]);
  const qname = encodeName(hostname);
  const question = new Uint8Array([...qname, 0x00, 0x01, 0x00, 0x01]); // A IN
  const msg = new Uint8Array(header.length + question.length);
  msg.set(header, 0);
  msg.set(question, header.length);
  return msg;
}

function toBase64Url(bytes) {
  let bin = "";
  for (const b of bytes) bin += String.fromCharCode(b);
  const b64 = btoa(bin);
  return b64.replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}

/**
 * Parse DNS response enough to know if the name is usable.
 * Filtering resolvers typically return NXDOMAIN / empty answers / sinkholes.
 */
export function parseDnsResponse(buffer) {
  const bytes = new Uint8Array(buffer);
  if (bytes.length < 12) {
    return { ok: false, rcode: -1, answers: 0, addresses: [] };
  }
  const flags = (bytes[2] << 8) | bytes[3];
  const rcode = flags & 0x0f;
  const ancount = (bytes[6] << 8) | bytes[7];
  const addresses = [];

  let offset = 12;
  const qdcount = (bytes[4] << 8) | bytes[5];
  for (let q = 0; q < qdcount; q++) {
    while (offset < bytes.length && bytes[offset] !== 0) {
      if ((bytes[offset] & 0xc0) === 0xc0) {
        offset += 2;
        break;
      }
      offset += 1 + bytes[offset];
    }
    if (offset < bytes.length && bytes[offset] === 0) offset += 1;
    offset += 4;
  }

  for (let a = 0; a < ancount && offset + 12 <= bytes.length; a++) {
    if ((bytes[offset] & 0xc0) === 0xc0) offset += 2;
    else {
      while (offset < bytes.length && bytes[offset] !== 0) {
        offset += 1 + bytes[offset];
      }
      offset += 1;
    }
    if (offset + 10 > bytes.length) break;
    const type = (bytes[offset] << 8) | bytes[offset + 1];
    const rdlength = (bytes[offset + 8] << 8) | bytes[offset + 9];
    offset += 10;
    if (type === 1 && rdlength === 4 && offset + 4 <= bytes.length) {
      addresses.push(
        `${bytes[offset]}.${bytes[offset + 1]}.${bytes[offset + 2]}.${bytes[offset + 3]}`
      );
    }
    offset += rdlength;
  }

  return { ok: true, rcode, answers: ancount, addresses };
}

/** Known sinkhole / block landing IPs used by filtering DNS providers. */
const SINKHOLES = new Set([
  "0.0.0.0",
  "127.0.0.1",
  // OpenDNS / FamilyShield block pages
  "146.112.61.104",
  "146.112.61.105",
  "146.112.61.106",
  "146.112.61.107",
  "146.112.61.108",
  "146.112.61.109",
  "146.112.61.110",
  "146.112.61.111",
  // Do NOT add 146.112.59.12 — that is the real A record for
  // internetbadguys.com (OpenDNS test domain), not a generic sinkhole.
  // AdGuard family/block
  "94.140.14.33",
  "94.140.14.34",
  "94.140.14.35",
  "94.140.14.36",
  "94.140.15.33",
  "94.140.15.34",
  "94.140.15.35",
  "94.140.15.36",
  // DNS4EU protective block page (documented blackhole, Scaleway)
  "51.15.69.11",
  // CIRA Canadian Shield Protected currently lands blocked names on these
  // CloudFront addresses instead of NXDOMAIN. Legitimate answers use other IPs.
  "75.2.110.227",
  "99.83.178.7",
]);

/** Unfiltered reference resolver — used to distinguish typos from blocks. */
export const REFERENCE_DOH = "https://cloudflare-dns.com/dns-query";

export function isSinkholeAddress(ip) {
  return SINKHOLES.has(ip);
}

/**
 * Classify a DoH answer. NXDOMAIN alone is NOT treated as a block —
 * unfiltered resolvers also return NXDOMAIN for typos.
 */
export function classifyDnsAnswer(parsed) {
  if (!parsed?.ok) return { kind: "error" };
  if (
    parsed.addresses.length > 0 &&
    parsed.addresses.every((ip) => SINKHOLES.has(ip))
  ) {
    return { kind: "sinkhole", addresses: parsed.addresses };
  }
  if (parsed.rcode === 3 || parsed.addresses.length === 0) {
    return { kind: "nxdomain", rcode: parsed.rcode };
  }
  return { kind: "allow", addresses: parsed.addresses };
}

async function dohPost(dohUrl, query, signal) {
  return fetch(dohUrl, {
    method: "POST",
    headers: {
      "Content-Type": "application/dns-message",
      Accept: "application/dns-message",
    },
    body: query,
    signal,
  });
}

async function dohGet(dohUrl, query, signal) {
  const join = dohUrl.includes("?") ? "&" : dohUrl.endsWith("/") ? "?" : "?";
  const url = `${dohUrl}${join}dns=${toBase64Url(query)}`;
  return fetch(url, {
    method: "GET",
    headers: { Accept: "application/dns-message" },
    signal,
  });
}

export async function resolveViaDoh(dohUrl, hostname, timeoutMs = 3500) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const query = buildDnsQuery(hostname);
    let res = await dohPost(dohUrl, query, controller.signal);
    if (!res.ok) {
      res = await dohGet(dohUrl, query, controller.signal);
    }
    if (!res.ok) {
      return {
        blocked: false,
        kind: "error",
        error: `HTTP ${res.status}`,
        parsed: null,
      };
    }
    const buf = await res.arrayBuffer();
    const parsed = parseDnsResponse(buf);
    const classified = classifyDnsAnswer(parsed);
    return {
      blocked: classified.kind === "sinkhole",
      kind: classified.kind,
      error: null,
      parsed,
    };
  } catch (err) {
    return {
      blocked: false,
      kind: "error",
      error: String(err?.message || err),
      parsed: null,
    };
  } finally {
    clearTimeout(timer);
  }
}

/**
 * For NXDOMAIN / empty answers from a filtering resolver, confirm against an
 * unfiltered reference DoH. If the reference also fails → typo / nonexistent
 * (do not claim "blocked"). If the reference resolves → real filter block.
 */
export async function resolveWithConfirmation(dohUrl, hostname, timeoutMs = 3500) {
  const primary = await resolveViaDoh(dohUrl, hostname, timeoutMs);
  if (primary.error) return primary;
  if (primary.kind === "sinkhole") {
    return { ...primary, blocked: true };
  }
  if (primary.kind === "allow") {
    return { ...primary, blocked: false };
  }
  if (primary.kind !== "nxdomain") {
    return { ...primary, blocked: false };
  }

  // Skip confirmation if checking the reference itself
  if (dohUrl.includes("cloudflare-dns.com")) {
    return { ...primary, blocked: false, kind: "nxdomain-unconfirmed" };
  }

  const ref = await resolveViaDoh(REFERENCE_DOH, hostname, timeoutMs);
  if (ref.error || ref.kind === "nxdomain" || ref.kind === "error") {
    return {
      ...primary,
      blocked: false,
      kind: "nonexistent",
      reference: ref,
    };
  }
  // Reference resolved → filtering resolver hid a real name
  return {
    ...primary,
    blocked: true,
    kind: "nxdomain-block",
    reference: ref,
  };
}
