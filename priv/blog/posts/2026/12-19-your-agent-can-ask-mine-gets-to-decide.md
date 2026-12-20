%{
  title: "Your Agent Can Ask. Mine Gets to Decide.",
  author: "Christian Koch",
  excerpt: "When an agent asks another company to reconcile an invoice, the company decides whether to take the job.",
  tags: ["AI Agents", "Distributed Systems", "Authorization"]
}
---

My agent can mark an invoice urgent from my laptop. It’s still Acme’s ledger.

Say I ask my personal agent to reconcile invoice INV-8841. It sends the request to Acme’s billing worker. Acme runs that worker, controls access to the invoice, and owns any changes to its books. My agent can tell Acme what I want. Acme gets to decide what it will do.

That’s the part of the actor model I care about here. Put a mailbox around the whole node, and the caller has a place to send a request. The organization that owns the inbox gets to decide what happens when the request arrives. That’s the boundary I drew in the Actor Federation Protocol, or AFP, an early proposal I introduced on the Gearflow blog. [Read the original post.](https://gearflow.com/blog/what-if-every-agent-node-were-an-actor)

## Delivered is a transport status

My laptop sends a signed `work.requested` envelope naming Acme’s billing worker, the invoice, and the requested action. If the worker is offline, a relay can hold the message for it. The relay can sign a `receipt` with its own identity. At that point I know where the request landed. Acme’s worker may still be offline.

When the worker reads the envelope, it can verify the signature and check the delegation. Then it applies Acme’s own rules. Does this customer have access to the invoice? Does this kind of reconciliation require a person to review it? Does the billing team have capacity?

A `work.rejected` response tells my agent that Acme declined the request. A `work.accepted` response says Acme has agreed to run it. The requester then grants a time-limited lease for that attempt. Completion comes later, in its own message. If all my laptop has is the relay receipt, the status I want to see is “delivered.” Calling it “accepted” would make a promise on Acme’s behalf.

## Give the worker only the authority it needs

The envelope signature answers a specific question. Which node signed this request? A valid signature from my laptop tells Acme which node asked. Acme still needs evidence that someone with authority permitted the action.

Take the expense example from the proposal. If I have authority to approve expenses and can delegate it, I can let my personal agent approve expenses up to $100. For a specific job, my agent can pass on a narrower permission in a UCAN, a verifiable capability token. If one $80 expense needs approval, the delegated permission can be limited to that expense and expire at a set time. The receiving node can check the chain back to the original grant and verify that the new permission fits inside it.

For INV-8841, I’d scope the request’s capability to reconciling that invoice for a limited time. Acme’s worker receives that scoped delegation. Its access to Acme’s ledger comes from Acme. If reconciliation turns up a duplicate payment, issuing a refund is a separate action, with its own authorization and Acme’s own rules.

## Urgent to whom?

My laptop sends the invoice with `priority: high`. It’s month-end for me. It may also be month-end for every other customer in Acme’s queue. Acme can weigh my priority against its own deadlines and capacity.

Now say I find the missing credit memo and ask my agent to cancel. If Acme’s worker has accepted the job and is still comparing records, it can stop and acknowledge the cancellation. If it has already started an irreversible ledger posting, it can decline. My agent needs the worker’s response before it tells me the job was canceled. A correction after posting is its own billing action.

## What survives a bridge?

MCP can connect Acme’s worker to the tools it uses to look up the invoice. A2A already gives agents a way to submit tasks and track progress. AFP proposes additional semantics for this exchange. A relay can confirm delivery while the receiver retains the decision to accept. The requester grants a lease and assigns a fencing token that identifies the attempt, so a result from a superseded attempt cannot overwrite the current one at the requester. Delegated authority travels with the request as a scoped capability.

A basic AFP-to-A2A bridge can carry the invoice task and return its result. That exchange alone leaves out relay-backed mailbox semantics, requester-granted leases, and fencing. Scoped delegation also needs an explicit mapping if the receiver is going to enforce it. [Read the AFP proposal.](https://github.com/GearFlowDev/desk-actor-protocol)

Before I wire up two agents across organizations, I want to walk through one request with the people who own both ends. Who can authorize the invoice lookup, the reconciliation, or the refund? When the request reaches the other organization, who can decline it?
