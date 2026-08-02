"use client";

// React port of showNexoraDialog() + settingsToast() from v2-dashboard.js. Exposes
// a promise-based `dialog(options)` returning { confirmed, values } and a `toast()`.
import { createContext, useCallback, useContext, useRef, useState, type ReactNode } from "react";

export type DialogField = {
  name: string;
  label?: string;
  type?: "text" | "url" | "number" | "textarea";
  value?: string;
  placeholder?: string;
  required?: boolean;
};

export type DialogOptions = {
  title: string;
  message?: string;
  confirmText?: string;
  cancelText?: string;
  variant?: "default" | "danger";
  fields?: DialogField[];
  showCancel?: boolean;
};

export type DialogResult = { confirmed: boolean; values: Record<string, string> };

type Ctx = {
  dialog: (opts: DialogOptions) => Promise<DialogResult>;
  toast: (message: string) => void;
};

const DialogContext = createContext<Ctx>({
  dialog: async () => ({ confirmed: false, values: {} }),
  toast: () => {},
});

export function useDialog() {
  return useContext(DialogContext);
}

export function DialogProvider({ children }: { children: ReactNode }) {
  const [opts, setOpts] = useState<DialogOptions | null>(null);
  const [values, setValues] = useState<Record<string, string>>({});
  const [toastMsg, setToastMsg] = useState<string | null>(null);
  const resolver = useRef<((r: DialogResult) => void) | null>(null);
  const toastTimer = useRef<number | null>(null);

  const dialog = useCallback((options: DialogOptions) => {
    const seed: Record<string, string> = {};
    (options.fields || []).forEach((f) => (seed[f.name] = f.value || ""));
    setValues(seed);
    setOpts(options);
    return new Promise<DialogResult>((resolve) => {
      resolver.current = resolve;
    });
  }, []);

  const close = useCallback((confirmed: boolean) => {
    resolver.current?.({ confirmed, values });
    resolver.current = null;
    setOpts(null);
  }, [values]);

  const toast = useCallback((message: string) => {
    setToastMsg(message);
    if (toastTimer.current) window.clearTimeout(toastTimer.current);
    toastTimer.current = window.setTimeout(() => setToastMsg(null), 2600);
  }, []);

  return (
    <DialogContext.Provider value={{ dialog, toast }}>
      {children}

      {opts && (
        <div
          className="nexora-modal-backdrop open"
          onMouseDown={(e) => {
            if (e.target === e.currentTarget) close(false);
          }}
        >
          <div className="nexora-modal" role="dialog" aria-modal="true">
            <div className="nexora-modal-header">
              <div className={`nexora-modal-icon${opts.variant === "danger" ? " danger" : ""}`} aria-hidden="true">
                {opts.variant === "danger" ? (
                  <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <path d="M10.29 3.86 1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z" />
                    <line x1="12" y1="9" x2="12" y2="13" />
                    <line x1="12" y1="17" x2="12.01" y2="17" />
                  </svg>
                ) : (
                  <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
                  </svg>
                )}
              </div>
              <div>
                <h2 className="nexora-modal-title">{opts.title}</h2>
                {opts.message && <p className="nexora-modal-message">{opts.message}</p>}
              </div>
            </div>

            {(opts.fields?.length ?? 0) > 0 && (
              <div className="nexora-modal-body">
                {opts.fields!.map((f) => (
                  <div className="nexora-modal-field" key={f.name}>
                    <label htmlFor={`nexora-field-${f.name}`}>{f.label || f.name}</label>
                    {f.type === "textarea" ? (
                      <textarea
                        id={`nexora-field-${f.name}`}
                        rows={3}
                        placeholder={f.placeholder}
                        value={values[f.name] ?? ""}
                        onChange={(e) => setValues((v) => ({ ...v, [f.name]: e.target.value }))}
                      />
                    ) : (
                      <input
                        id={`nexora-field-${f.name}`}
                        type={f.type || "text"}
                        placeholder={f.placeholder}
                        value={values[f.name] ?? ""}
                        onChange={(e) => setValues((v) => ({ ...v, [f.name]: e.target.value }))}
                        onKeyDown={(e) => {
                          if (e.key === "Enter") {
                            e.preventDefault();
                            close(true);
                          }
                        }}
                      />
                    )}
                  </div>
                ))}
              </div>
            )}

            <div className="nexora-modal-actions">
              {opts.showCancel !== false && (
                <button type="button" className="nexora-modal-btn" onClick={() => close(false)}>
                  {opts.cancelText || "Cancel"}
                </button>
              )}
              <button
                type="button"
                className={`nexora-modal-btn ${opts.variant === "danger" ? "danger" : "primary"}`}
                onClick={() => close(true)}
              >
                {opts.confirmText || "Continue"}
              </button>
            </div>
          </div>
        </div>
      )}

      {toastMsg && <div className="settings-toast show">{toastMsg}</div>}
    </DialogContext.Provider>
  );
}
