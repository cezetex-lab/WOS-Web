import { useEffect, useState } from 'react';
import { subscribeRpcErrors, clearRpcErrors, type RpcUiError } from '@/lib/rpc-error-bus';

export default function RpcErrorBanner() {
  const [errors, setErrors] = useState<RpcUiError[]>([]);
  useEffect(() => subscribeRpcErrors(setErrors), []);

  if (errors.length === 0) return null;

  return (
    <div
      role="alert"
      aria-live="assertive"
      className="fixed bottom-4 left-1/2 -translate-x-1/2 z-[9999] max-w-xl w-[90vw] bg-red-600 text-white rounded-lg shadow-lg p-3 text-sm"
    >
      <div className="flex items-start justify-between gap-2">
        <div className="space-y-1">
          {errors.slice(0, 3).map((e) => (
            <div key={e.at}>
              <span className="font-semibold">{e.fn}:</span> {e.message}
            </div>
          ))}
        </div>
        <button
          onClick={clearRpcErrors}
          className="text-white/80 hover:text-white font-bold px-2"
          aria-label="Dismiss"
        >
          ×
        </button>
      </div>
    </div>
  );
}