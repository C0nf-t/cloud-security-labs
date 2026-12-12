# Lab 01: Kubernetes Microsegmentation with NetworkPolicy

> **Case study.** All companies are fictional. Regulations, frameworks, products and tools are real.

| | |
|---|---|
| **Client** | Pulse Connected Fitness |
| **Industry** | Connected fitness / health app |
| **Environment** | Subscription fitness app on Kubernetes: web frontend, API, and a Postgres database holding workout and heart-rate data |
| **Your role** | Cloud security engineer |
| **Time** | 30–45 min |
| **Cost** | 🟢 Free, runs locally |

## The situation
A penetration test showed that a compromised frontend pod could connect straight to the database. Every pod can reach every other pod. Pulse handles health data from wearables and takes card payments for subscriptions, and its auditor wants proof of segmentation.

## The ask
> "Lock down which services can talk to which, and prove it with a before-and-after test."

## Regulatory & framework landscape
- **FTC Health Breach Notification Rule:** applies to health and fitness apps that aren't covered by HIPAA.
- **PCI DSS v4.0.1 Req 1.2/1.3 and 11.4.5:** segmentation controls and segmentation testing.
- **CIS Kubernetes Benchmark 5.3.2:** every namespace has NetworkPolicies. **NIST SP 800-207:** microsegmentation as a Zero Trust principle.

## Industry controls to know
- Default-deny ingress (and egress) per namespace
- Allow only frontend → api:8080 and api → db:5432
- Before/after connectivity matrix as evidence
- DNS egress allowed explicitly so pods still resolve names

## Your engagement tasks
1. Install `kind` (free) and create a cluster with the default CNI disabled, then install **Calico**. kind's default CNI doesn't enforce NetworkPolicy, and that's a classic gotcha.
2. Deploy three pods with labels `tier=frontend|api|db` in namespace `pulse` (e.g. `nginx` for api/db listening on 8080/5432 and `busybox` for frontend). Write `test_matrix.sh` that tries every pod-to-pod connection with `nc -zv -w 2` and prints a matrix.
3. Apply `default-deny.yaml`, then `allow-frontend-to-api.yaml`, `allow-api-to-db.yaml` and a DNS egress policy. Re-run the matrix.
4. Write `SEGMENTATION_EVIDENCE.md`: before/after matrices, policies applied, and a PCI 11.4.5-style paragraph an assessor could accept. Then delete the cluster (`kind delete cluster`).

## Client deliverable
NetworkPolicy manifests plus before/after segmentation evidence.

## Tools
kind, Calico, kubectl, Docker Desktop or Colima (free for personal use)

## 🎓 Certification alignment
| Cert | Domains reinforced |
|---|---|
| **CISM** | D3 Information Security Program |
| **CISA** | D5 Protection of Information Assets |
| **CCSP** | D3 Cloud Platform & Infrastructure Security · D1 Cloud Concepts, Architecture & Design |
| **Vendor** | CKS-style skills: NetworkPolicy, CNI behaviour |

**Exam concepts to reinforce:**
- Microsegmentation and lateral movement
- Segmentation testing as audit evidence
- Shared responsibility in managed Kubernetes

## 🎤 Interview drill
Answer each one out loud in under 90 seconds, then write your best answer in this README.
1. How would you microsegment a Kubernetes application, and how do you prove it works?
2. Why might a NetworkPolicy have no effect in a cluster?
3. Compare Kubernetes NetworkPolicy with cloud security groups and a service mesh for segmentation.

## Interview talking point
"I implemented default-deny Kubernetes microsegmentation with Calico for a health app and produced before/after connectivity evidence suitable for a PCI segmentation test."

---
*When finished, add the write-up sections from [LAB_TEMPLATE.md](../../LAB_TEMPLATE.md) below: what I built, how to run, sample output, lessons learned, resume bullet.*
