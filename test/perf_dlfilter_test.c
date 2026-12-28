#include "perf_dlfilter.h"
#include <assert.h>
#include <stddef.h>

extern struct perf_dlfilter_fns perf_dlfilter_fns;

static const struct perf_dlfilter_al *resolve(void *ctx) { return ctx; }

static int filter(__u32 flags) {
  struct perf_dlfilter_sample sample = {.flags = flags};
  struct perf_dlfilter_al location = {.sym = "raise_after"};
  return filter_event_early(NULL, &sample, &location);
}

int main(void) {
  perf_dlfilter_fns.resolve_ip = resolve;
  perf_dlfilter_fns.resolve_addr = resolve;

  // Both endpoints resolve to the same symbol, as in ocaml_exceptions.perf.
  assert(filter(PERF_DLFILTER_FLAG_BRANCH | PERF_DLFILTER_FLAG_CALL) == 0);
  assert(filter(PERF_DLFILTER_FLAG_BRANCH | PERF_DLFILTER_FLAG_RETURN) == 0);
  assert(filter(PERF_DLFILTER_FLAG_BRANCH | PERF_DLFILTER_FLAG_TRACE_END) == 0);
  assert(filter(PERF_DLFILTER_FLAG_BRANCH) == 1);
  assert(filter(PERF_DLFILTER_FLAG_BRANCH | PERF_DLFILTER_FLAG_CONDITIONAL) == 1);
  assert(filter(PERF_DLFILTER_FLAG_BRANCH | PERF_DLFILTER_FLAG_IN_TX) == 1);
  return 0;
}
