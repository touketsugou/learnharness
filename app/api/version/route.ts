/**
 * GET /api/version — the version of the app serving this API (package.json),
 * the same number the web's Settings shows. The iOS app shows it on its
 * Server page.
 *
 *   GET → 200 {version}
 */

import packageJson from "../../../package.json" with { type: "json" };

export function GET() {
	return Response.json({ version: packageJson.version }, { headers: { "Cache-Control": "no-store" } });
}
