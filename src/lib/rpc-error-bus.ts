// src/lib/rpc-error-bus.ts — bus global untuk menampilkan error RPC di UI.
//
// Tujuan: call site yang memakai supabase.rpc() langsung (tanpa wrapper) tetap
// bisa melaporkan kegagalan ke UI, tanpa harus mengubah 60+ file satu per satu.

export interface RpcUiError {
  fn: string;
  message: string;
  at: number;
  accessDenied?: boolean;
}

type Listener = (errors: RpcUiError[]) => void;

const MAX = 5;
let errors: RpcUiError[] = [];
const listeners = new Set<Listener>();

export function emitRpcError(fn: string, message: string): void {
  const accessDenied = /akses ditolak/i.test(message) || /42501/.test(message);
  const err: RpcUiError = { fn, message, at: Date.now(), accessDenied };
  errors = [err, ...errors].slice(0, MAX);
  listeners.forEach((l) => l(errors));
  // Auto-dismiss expected permission checks so they don't spam users;
  // schema/transport errors stay until dismissed.
  if (accessDenied) {
    setTimeout(() => {
      errors = errors.filter((e) => e.at !== err.at);
      listeners.forEach((l) => l(errors));
    }, 3000);
  }
}

export function clearRpcErrors(): void {
  errors = [];
  listeners.forEach((l) => l(errors));
}

export function subscribeRpcErrors(listener: Listener): () => void {
  listeners.add(listener);
  listener(errors);
  return () => listeners.delete(listener);
}

export function getRpcErrors(): RpcUiError[] {
  return errors;
}