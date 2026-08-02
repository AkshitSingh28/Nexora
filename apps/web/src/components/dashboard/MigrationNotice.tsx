// Honest placeholder for dashboard features whose behavior still lives in the
// 4,723-line v2-dashboard.js and is being decomposed into typed React + hooks.
// Rendered inside the preserved dashboard chrome so navigation and layout match.
export function MigrationNotice({ feature }: { feature: string }) {
  return (
    <div
      style={{
        background: "var(--bg-card, #fff)",
        border: "1px solid var(--border-color, var(--border-light, rgba(0,0,0,0.08)))",
        borderRadius: 12,
        padding: 32,
        marginTop: 16,
      }}
    >
      <h3 style={{ marginTop: 0, marginBottom: 8 }}>{feature}</h3>
      <p style={{ color: "var(--text-body, var(--text-muted, #888))", lineHeight: 1.7, margin: 0 }}>
        This area&apos;s interactive logic is being ported from the legacy dashboard script into
        typed React components and Firestore hooks. The layout, navigation, and styling are already
        in place.
      </p>
    </div>
  );
}
