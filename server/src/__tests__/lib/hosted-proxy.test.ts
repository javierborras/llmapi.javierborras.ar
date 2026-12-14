import { afterEach, expect, it, vi } from 'vitest';
import { execFileSync } from 'node:child_process';
import { detectSystemProxy } from '../../lib/proxy.js';

vi.mock('node:child_process', () => ({ execFileSync: vi.fn() }));
afterEach(() => vi.unstubAllEnvs());

it('does not execute system proxy discovery in hosted mode', () => {
  vi.stubEnv('FREEAPI_HOSTED_MODE', '1');
  expect(detectSystemProxy()).toEqual({ url: '', source: 'none' });
  expect(execFileSync).not.toHaveBeenCalled();
});
