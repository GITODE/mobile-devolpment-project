import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { readFileSync, readdirSync } from 'node:fs';
import { test } from 'node:test';
import { PGlite } from '@electric-sql/pglite';

test('a phone token belongs only to the signed-in user', async (t) => {
  const db = new PGlite();
  t.after(() => db.close());
  await db.exec(`
    create role authenticated;
    create role anon;
    create schema auth;
    create table auth.users(id uuid primary key, raw_user_meta_data jsonb);
    create function auth.uid() returns uuid language sql stable as $$
      select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
    $$;
    grant usage on schema auth to authenticated;
  `);
  const migrations = new URL('../../supabase/migrations/', import.meta.url);
  for (const name of readdirSync(migrations).filter((f) => f.endsWith('.sql')).sort()) {
    await db.exec(readFileSync(new URL(name, migrations), 'utf8'));
  }
  const [a, b] = [randomUUID(), randomUUID()];
  for (const id of [a, b]) await db.query('insert into auth.users values ($1)', [id]);
  const as = async (id) => {
    await db.exec('reset role; set role authenticated');
    await db.query("select set_config('request.jwt.claim.sub',$1,false)", [id]);
  };
  const owners = async () => {
    await db.exec('reset role');
    return (await db.query('select user_id from public.device_tokens')).rows.map((r) => r.user_id);
  };

  await as(a);
  await db.query("select public.register_device_token('phone')");
  await assert.rejects(db.query('select * from public.device_tokens'), { code: '42501' });
  await as(b);
  await db.query("select public.remove_device_token('phone')");
  assert.deepEqual(await owners(), [a]);
  await as(b);
  await db.query("select public.register_device_token('phone')");
  assert.deepEqual(await owners(), [b]);
  await as(b);
  await db.query("select public.remove_device_token('phone')");
  assert.deepEqual(await owners(), []);
});
