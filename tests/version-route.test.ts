/**
 * GET /api/version — answers package.json's version, uncached.
 */
import assert from "node:assert/strict";
import { describe, it } from "node:test";
import packageJson from "../package.json" with { type: "json" };
import { GET } from "../app/api/version/route.ts";

describe("GET /api/version", () => {
	it("answers the app's package version without caching", async () => {
		const response = GET();
		assert.equal(response.status, 200);
		assert.equal(response.headers.get("Cache-Control"), "no-store");
		assert.deepEqual(await response.json(), { version: packageJson.version });
	});
});
