import { beforeEach, describe, it, expect, vi } from "vitest";
import { actionAuthority, readActions, saveAction } from "@/lib/sales-audit-actions.server";
import { saveActionInput } from "@/lib/sales-audit-actions";
const fixture=vi.hoisted(()=>({resolve:vi.fn(),rpc:vi.fn()}));
vi.mock("@/lib/access.server",()=>({
  resolveCaller:fixture.resolve,
  requireWrite:(c:{readOnly:boolean})=>{if(c.readOnly)throw new Error("read-only");},
}));
const input=saveActionInput.parse({
  adminToken:"synthetic-token",from:"2026-01-01",to:"2026-01-15",
  actionId:"10000000-0000-4000-8000-000000000001",requestId:"20000000-0000-4000-8000-000000000001",
  expectedRevision:0,fields:{title:"Review",owner:"Manager",due:"2026-01-20",status:"open",note:"Synthetic review"},
});
beforeEach(()=>{fixture.resolve.mockReset();fixture.rpc.mockReset();fixture.resolve.mockResolvedValue({scope:"authority",readOnly:false,userId:"verified",profile:{name:"Admin"}});});
describe("sales audit action server boundary",()=>{
  it("denies agents before querying the database",async()=>{
    fixture.resolve.mockResolvedValue({scope:"agent",readOnly:false});
    await expect(readActions(null,input.from,input.to,{rpc:fixture.rpc})).rejects.toThrow("access required");
    expect(fixture.rpc).not.toHaveBeenCalled();
  });
  it("permits HQ read, refuses HQ write before database call",async()=>{
    fixture.resolve.mockResolvedValue({scope:"authority",readOnly:true});
    fixture.rpc.mockResolvedValue({data:[],error:null});
    expect(await readActions(null,input.from,input.to,{rpc:fixture.rpc})).toMatchObject({ready:true,canWrite:false});
    fixture.rpc.mockClear();
    await expect(saveAction(input,{rpc:fixture.rpc})).rejects.toThrow("read-only");
    expect(fixture.rpc).not.toHaveBeenCalled();
  });
  it("never treats missing schema as an empty ready tracker",async()=>{
    fixture.rpc.mockResolvedValue({data:null,error:{code:"PGRST202",message:"not found"}});
    expect(await readActions(null,input.from,input.to,{rpc:fixture.rpc})).toMatchObject({ready:false,canWrite:false});
    await expect(saveAction(input,{rpc:fixture.rpc})).rejects.toThrow("not activated");
  });
  it("derives actor from verified session, rejects malformed calendar dates",async()=>{
    expect(await actionAuthority(input.adminToken,true)).toMatchObject({key:"account:verified",label:"Admin"});
    expect(saveActionInput.safeParse({...input,from:"2026-02-30"}).success).toBe(false);
  });
});
