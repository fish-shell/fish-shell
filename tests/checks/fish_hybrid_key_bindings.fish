# Verify that fish_hybrid_key_bindings works under `fish -N` (#12006).

#RUN: %fish %s

set -l fish (status fish-path)

$fish --no-config -c 'fish_hybrid_key_bindings; if test (bind | wc -l) -gt 100; echo HYBRID_BINDS_OK; else; echo HYBRID_BINDS_BAD; end'
# CHECK: HYBRID_BINDS_OK

# Normal invocation still works.
$fish -c 'fish_hybrid_key_bindings; if test (bind | wc -l) -gt 100; echo HYBRID_BINDS_OK; else; echo HYBRID_BINDS_BAD; end'
# CHECK: HYBRID_BINDS_OK
