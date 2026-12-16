# Lab 09: AWS Edge, Transit Gateway and Egress Review

> **Case study.** All companies and data are fictional. Regulations, frameworks, products and tools are real.

| | |
|---|---|
| **Client** | Larkspur Compute |
| **Industry** | AI inference provider (customers call its models through an API) |
| **Environment** | Four VPCs (edge, production control plane, inspection, vendor) joined by a transit gateway |
| **Your role** | Cloud network security engineer |
| **Time** | 45–60 min |
| **Cost** | 🟢 Free. Runs locally against saved data. No cloud account, firewall or switch needed. |
| **Learning rotation ID** | CLD-06 |

## The situation
Larkspur's public API and control plane run in AWS, next to its own data centers. The design says all traffic between VPCs and out to the internet passes through an inspection VPC. Several "temporary" changes were made during a launch.

## The ask
> "Tell me what the internet can really reach, what skips our inspection firewall, and fix it in Terraform without taking the API down."

## Framework landscape
- **NIST SP 800-53 Rev. 5 SC-7** (boundary protection), **AC-4** (information flow), **SC-8** (protecting data in transit).
- **CIS AWS Foundations Benchmark:** no admin ports open to the internet.
- **CSA Cloud Controls Matrix v4:** Infrastructure & Virtualization Security domain.
- **AWS Well-Architected, Security Pillar:** protecting networks.

## Ideas to know
- **Exposed takes more than an open group.** The internet needs a public address, a route through an internet gateway, and a rule that allows it.
- **A transit gateway uses the route table its attachment is associated with.** The most specific route wins, so one propagated route can beat the default route to inspection.
- **Check both directions.** If a connection goes out one way and comes back through a stateful firewall, think about what that firewall sees.
- **Reference security groups, not wide ranges.** `10.0.0.0/8` means every network you will ever connect.

## Lab files provided
| File | What it is |
|---|---|
| `fixtures/vpcs.json, subnets.json` | Networks |
| `fixtures/route-tables.json` | VPC route tables and which subnets use them |
| `fixtures/transit-gateway.json` | Attachments, associations and routes |
| `fixtures/security-groups.json` | Inbound rules |
| `fixtures/network-interfaces.json` | What uses each security group, with any public address |
| `fixtures/load-balancers.json` | Listeners, TLS policies and targets |

Some of the data is clean and some isn't. Finding which, and proving it, is the lab.

## Your engagement tasks
1. **Map real exposure (`exposure.py`).** List what the internet can reach and on which port. Keep open-but-unused groups in a separate cleanup list.
2. **Trace the paths.** For each subnet, show the path to the internet and to each other VPC. Name every path that skips inspection.
3. **Check the load balancers.** Find plain HTTP, old TLS policies and internal tools that face the internet.
4. **Find the blast radius.** If the vendor VPC is compromised, what can it try to reach in production? Trace the reply path too.
5. **Fix it in Terraform (`terraform/`).** Security group rules, transit gateway association and propagation, and the HTTPS listener. Run `fmt -check` and `validate` only. No `plan` or `apply`.
6. **Write the change plan.** Order the fixes so the public API stays up. Say how you would confirm each one with VPC Flow Logs or Reachability Analyzer.

## Work with AI, then check it
Use an AI assistant on at least one task if you like. Keep a short `ai-log.md`: what you asked for, what it got wrong or left out, and how you caught it. Write at least one test with an answer you worked out by hand. You have to be able to explain every line without the assistant.

## Client deliverable
A findings table ranked by real exposure, a before-and-after path diagram, and Terraform that passes `validate`.

## Tools
Python 3 standard library, Terraform with the AWS provider (validate only; no AWS account). The data follows the shape of AWS CLI output, trimmed.

## 🎓 Certification alignment
| Cert | Domains reinforced |
|---|---|
| **CCSP** | D3 Cloud Platform & Infrastructure Security · D5 Cloud Security Operations |
| **CISM** | D2 Information Security Risk Management |

## 🎤 Interview drill
Answer each one out loud in under 90 seconds, then write your best answer in this README.
1. How do you decide whether an AWS resource is really exposed to the internet?
2. Explain transit gateway association and propagation as if I were new to AWS.
3. How would you force all outbound traffic through inspection, and how would you catch someone going around it?
4. Security group or network ACL: when do you use each?

## Interview talking point (once it's finished)
"In a lab I traced AWS exposure using addresses, routes and security groups together. That separated the real exposures from noise, and showed exactly which paths skipped inspection."

---
*When finished, add the write-up sections from [LAB_TEMPLATE.md](../../LAB_TEMPLATE.md) below: what I built, how to run, sample output, lessons learned, resume bullet.*
