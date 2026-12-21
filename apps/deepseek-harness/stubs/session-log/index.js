// Intentionally inert stub replacing the removed DeepSeek session-log upload
// component. The web profile rows referencing this package are disabled by the
// baked hardening patch (hardening.patch.yml) and by DSH_TELEMETRY_DISABLED,
// so this module is normally never imported; the export exists only so that a
// dynamic import of the package name cannot fail resolution.
export default function stubPlugin() {}
