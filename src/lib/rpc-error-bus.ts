// src/lib/rpc-error-bus.ts — bus global untuk menampilkan error RPC di UI.
//
// Tujuan: call site yang memakai supabase.rpc() langsung (tanpa wrapper) tetap
// bisa melaporkan kegagalan ke UI, tanpa harus mengubah 60+ file satu per satu.

export interface RpcUiError {
  fn: string;
  message: string;
  at: number;
}

type Listener = (errors: RpcUiError[]) => void;

const MAX = 5;
let errors: RpcUiError[] = [];
const listeners = new Set<Listener>();

export function emitRpcError(fn: string, message: string): void {
  errors = [{ fn, message, at: Date.now() }, ...errors].slice(0, MAX);
  listeners.forEach((l) => l(errors));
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