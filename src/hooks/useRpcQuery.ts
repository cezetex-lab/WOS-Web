/**
 * useRpcQuery — Generic hook for a single RPC call.
 * Replaces repetitive useState+useEffect+rpc boilerplate across 12+ pages.
 *
 * Features: cancelled-flag cleanup, isRpcError guard, optional select/projector.
 */
import { useState, useEffect, useCallback, useRef } from 'react';
import { rpc, isRpcError } from '@/lib/supabase-browser';
import type { RpcError } from '@/types';

export interface UseRpcQueryOptions<R> {
  fn: string;
  params?: Record<string, unknown>;
  enabled?: boolean;
  defaultValue: R;
  select?: (raw: unknown) => R;
}

export interface UseRpcQueryResult<R> {
  data: R;
  isLoading: boolean;
  error: RpcError | null;
  refetch: () => Promise<void>;
}

export function useRpcQuery<R>({
  fn,
  params,
  enabled = true,
  defaultValue,
  select,
}: UseRpcQueryOptions<R>): UseRpcQueryResult<R> {
  const [data, setData] = useState<R>(defaultValue);
  const [isLoading, setIsLoading] = useState(enabled);
  const [error, setError] = useState<RpcError | null>(null);

  const paramsKey = JSON.stringify(params ?? {});
  const stableParams = params ?? {};
  // Refs so inline select/defaultValue don't change effect identity every render.
  const selectRef = useRef(select);
  selectRef.current = select;
  const defaultRef = useRef(defaultValue);
  defaultRef.current = defaultValue;

  const fetchData = useCallback(async () => {
    setIsLoading(true);
    setError(null);

    const result = await rpc(fn, stableParams);

    if (isRpcError(result)) {
      setError(result);
      setData(defaultRef.current);
      setIsLoading(false);
      return;
    }

    const sel = selectRef.current;
    setData(sel ? sel(result) : (result as R));
    setIsLoading(false);
  }, [fn, paramsKey]); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    if (!enabled) {
      setIsLoading(false);
      return;
    }

    let cancelled = false;

    (async () => {
      const result = await rpc(fn, stableParams);

      if (cancelled) return;

      if (isRpcError(result)) {
        setError(result);
        setData(defaultRef.current);
      } else {
        const sel = selectRef.current;
        setData(sel ? sel(result) : (result as R));
      }

      setIsLoading(false);
    })();

    return () => { cancelled = true; };
  }, [fn, paramsKey, enabled]); // eslint-disable-line react-hooks/exhaustive-deps

  return { data, isLoading, error, refetch: fetchData };
}
