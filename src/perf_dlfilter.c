#include "perf_dlfilter.h"
#include <string.h>

struct perf_dlfilter_fns perf_dlfilter_fns = {0};

int start(void **data, void *ctx);
int stop(void *data, void *ctx);
int filter_event(void *data, const struct perf_dlfilter_sample *sample,
                 void *ctx);
int filter_event_early(void *data, const struct perf_dlfilter_sample *sample,
                       void *ctx) {
  // Only skip jumps within a symbol. Recursive calls and returns change
  // the stack even when both addresses resolve to the same symbol.
  const __u32 flags = sample->flags & ~PERF_DLFILTER_FLAG_IN_TX;
  if (flags != PERF_DLFILTER_FLAG_BRANCH &&
      flags != (PERF_DLFILTER_FLAG_BRANCH | PERF_DLFILTER_FLAG_CONDITIONAL)) {
    return 0;
  }

  const struct perf_dlfilter_al *resolved_ip =
      perf_dlfilter_fns.resolve_ip(ctx);
  const struct perf_dlfilter_al *resolved_addr =
      perf_dlfilter_fns.resolve_addr(ctx);

  // Only filter out events we for sure don't want. It's better to be less aggressive than
  // too aggressive, as being too aggressive will lead to broken traces, while being not
  // aggressive enough just makes things slower.
  if (resolved_ip && resolved_ip->sym && resolved_addr && resolved_addr->sym &&
      strcmp(resolved_ip->sym, resolved_addr->sym) == 0) {
    return 1;
  }

  return 0;
}
