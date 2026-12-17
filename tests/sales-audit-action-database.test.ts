import { PGlite } from "@electric-sql/pglite";
import { readFileSync } from "node:fs";
import { beforeAll, afterAll, describe, it, expect } from "vitest";
const db=new PGlite();
const id=(n:number)=>`10000000-0000-4000-8000-${String(n).padStart(12,"0")}`;
beforeAll(async()=>{
  await db.exec("CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role BYPASSRLS;");
  await db.exec(readFileSync(new URL("../docs/sales-audit-action-sync.sql",import.meta.url),"utf8"));
},30000);
afterAll(async()=>{await db.close();});
const append=async (action:number,request:number,revision:number,status="open",note="Synthetic review",from="2026-01-01")=>
  (await db.query<{result:{revision:number;status:string;note:string}}>("SELECT public.append_sales_audit_action($1,$2,$3,$4,'2026-01-15','Audit review','Sales manager','2026-01-20',$5,$6,'it-pin','IT Console') result",[id(action),id(request),revision,from,status,note])).rows[0]?.result;
describe("append-only sales audit actions",()=>{
  it("replays exactly once; rejects changed payload and stale revisions; retains history",async()=>{
    const first=await append(1,101,0);
    expect(first?.revision).toBe(1);
    expect(await append(1,101,0)).toEqual(first);
    await expect(append(1,101,0,"open","changed")).rejects.toThrow("Request key already used");
    expect((await append(1,102,1,"in_progress"))?.revision).toBe(2);
    await expect(append(1,103,1,"done")).rejects.toThrow("Stale");
    expect((await append(1,104,2,"done"))?.status).toBe("done");
    expect((await db.query<{n:number}>("SELECT count(*)::int n FROM public.sales_audit_action_events WHERE action_id=$1",[id(1)])).rows[0]?.n).toBe(3);
  });
  it("refuses immutable window changes and cannot rewrite history",async()=>{
    await append(2,201,0);
    await expect(append(2,202,1,"open","changed date","2026-01-02")).rejects.toThrow("immutable");
    await expect(db.query("UPDATE public.sales_audit_action_events SET note='rewrite' WHERE action_id=$1",[id(2)])).rejects.toThrow("append-only");
    await expect(db.query("DELETE FROM public.sales_audit_action_events WHERE action_id=$1",[id(2)])).rejects.toThrow("append-only");
  });
  it("denies anon and authenticated table and RPC access",async()=>{
    for(const role of ["anon","authenticated"]){
      await db.exec("SET ROLE "+role);
      try{
        await expect(db.query("SELECT * FROM public.sales_audit_action_events")).rejects.toThrow("permission denied");
        await expect(db.query("SELECT public.read_sales_audit_action_events('2026-01-01','2026-01-15')")).rejects.toThrow("permission denied");
        await expect(append(3,301,0)).rejects.toThrow("permission denied");
      }finally{await db.exec("RESET ROLE");}
    }
  });
  it("permits server role append/read and refuses direct rewrite",async()=>{
    await db.exec("SET ROLE service_role");
    try{
      expect((await append(4,401,0))?.revision).toBe(1);
      const result=await db.query<{events:unknown[]}>("SELECT public.read_sales_audit_action_events('2026-01-01','2026-01-15') events");
      expect(result.rows[0]?.events.length).toBeGreaterThan(0);
      await expect(db.query("UPDATE public.sales_audit_action_events SET note='rewrite'")).rejects.toThrow("permission denied");
    }finally{await db.exec("RESET ROLE");}
  });
});
