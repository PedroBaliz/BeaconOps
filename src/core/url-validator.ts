import { isIP } from "node:net";
import { isPublicIp } from "./safe-dns.js";

interface UrlValidationResult {
  ok: boolean;
  error?: string;
}

export function validatePublicUrl(
  input: string
): UrlValidationResult {
  let url: URL;

  try {
    url = new URL(input.trim());
  } catch {
    return {
      ok: false,
      error: "O formato da URL é inválido.",
    };
  }

  if (url.protocol !== "http:" && url.protocol !== "https:") {
    return {
      ok: false,
      error: "A URL deve utilizar HTTP ou HTTPS.",
    };
  }

  if (url.username || url.password) {
    return {
      ok: false,
      error: "URLs com credenciais não são permitidas.",
    };
  }

  const hostname = url.hostname
    .toLowerCase()
    .replace(/^\[|\]$/g, "");

  if (
    hostname === "localhost" ||
    hostname.endsWith(".localhost") ||
    hostname.endsWith(".local")
  ) {
    return {
      ok: false,
      error: "Endereços localhost ou locais não são permitidos.",
    };
  }

  if (isIP(hostname) !== 0) {
    if (!isPublicIp(hostname)) {
      return {
        ok: false,
        error: "Endereços IP privados ou reservados não são permitidos.",
      };
    }
  }

  return { ok: true };
}
