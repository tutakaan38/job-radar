import type { RawJob } from "../src/domain/job.js";
import type { FetchOutcome, SourceAdapter, SourceKind } from "../src/sources/types.js";

/**
 * Fixture listings are posted a week before the test runs. A fixed date ages
 * past MAX_LISTING_AGE_DAYS and the pipeline then drops every fixture job.
 */
const RECENTLY_POSTED = new Date(Date.now() - 7 * 86_400_000).toISOString();

export function rawJob(overrides: Partial<RawJob> & Pick<RawJob, "externalId">): RawJob {
  return {
    title: "Senior Software Engineer",
    company: "Acme",
    url: `https://example.com/jobs/${overrides.externalId}`,
    locations: ["Remote - Worldwide"],
    workplace: "remote",
    postedAt: RECENTLY_POSTED,
    ...overrides,
  };
}

/** A source whose next fetch result can be swapped between runs. */
export function fakeSource(id: string, kind: SourceKind = "ats") {
  let next: FetchOutcome = { results: [], errors: [] };
  const source: SourceAdapter & { respond(outcome: FetchOutcome): void } = {
    id,
    name: id,
    kind,
    homepage: `https://${id}.example`,
    minIntervalMinutes: 60,
    fetchJobs: async () => next,
    respond(outcome) {
      next = outcome;
    },
  };
  return source;
}
