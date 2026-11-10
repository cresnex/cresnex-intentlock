These .conf.draft files are planning inputs, NOT an autosetup-validated scene.
Run the installed skill preflight and certora-autosetup first. Merge its generated
base configuration and sanity-spec summary imports, then typecheck every spec.
Check immutable-validator linking and all external/self-call resolution in actual
reports; do not claim any proof with unresolved/unsound summaries. No optimistic
loop/recursion/fallback assumptions or transfer/authentication stubs are permitted.
No configs are executable by the supplied runner until reviewed and promoted to .conf.
