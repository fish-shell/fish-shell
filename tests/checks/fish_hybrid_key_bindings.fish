# Verify that fish_hybrid_key_bindings works under `fish -N` (#12006),
# where the reload handler is not available.

#RUN: %fish %s

set -l fish (status fish-path)

# Under --no-config the reload handler is unavailable, so the bindings
# must be installed directly instead of being deferred.
$fish --no-config -c 'fish_hybrid_key_bindings; if test (bind | wc -l) -gt 100; echo HYBRID_BINDS_OK; else; echo HYBRID_BINDS_BAD; end'
# CHECK: HYBRID_BINDS_OK

# Normal (interactive-ish) invocation still works.
$fish -c 'fish_hybrid_key_bindings; if test (bind | wc -l) -gt 100; echo HYBRID_BINDS_OK; else; echo HYBRID_BINDS_BAD; end'
# CHECK: HYBRID_BINDS_OK
