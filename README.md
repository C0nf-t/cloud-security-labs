# Cloud Security Labs

Hands-on labs on **AWS, Azure and GCP security tools**, focused on **microsegmentation, identity and Terraform**.

**Each lab is a consulting case study.** A fictional client in a specific industry brings a real problem, and I solve it in 30–45 minutes with code, mapped to real frameworks, the **CISM / CISA / CCSP** domains I'm studying, and an interview drill.

**Cost: $0.** 🟢 labs run locally. 🟡 labs use no-charge free-tier accounts and are torn down the same day. See [COST_SAFETY.md](COST_SAFETY.md) and `scripts/cost-sweep.sh`.

## Focus areas
| Area | Tools / Frameworks |
|---|---|
| Microsegmentation | Kubernetes NetworkPolicy, AWS security groups, Azure NSG/ASG, GCP firewall tags |
| Identity | AWS IAM Identity Center, IAM Access Analyzer, Entra ID, GCP Workload Identity, OIDC federation |
| Infrastructure as code | Terraform, Checkov, OPA/Conftest |
| Frameworks | NIST SP 800-207, CIS Benchmarks, PCI DSS, CSA CCM |

## Labs
| # | Lab | Client (fictional) | Industry | Tools | Rotation ID | Status | Cost |
|---|---|---|---|---|---|---|---|
| 01 | [Kubernetes Microsegmentation with NetworkPolicy](labs/01-k8s-microsegmentation-networkpolicy/) | Pulse Connected Fitness | Connected fitness / health app | kind, Calico, kubectl |  | Brief ready | 🟢 |
| 02 | AWS Security Group Lateral-Movement Analyzer | — | Online marketplace | Python, boto3 JSON | CLD-04 | Brief coming | 🟢 |
| 03 | Terraform: Segmented 3-Tier VPC with Policy Checks | — | Retailer | Terraform, Checkov, OPA | CLD-05 | Brief coming | 🟢 |
| 04 | AWS Identity: Permission Sets & Least Privilege | — | Distributor | IAM Identity Center, Access Analyzer | CLD-01 | Brief coming | 🟡 |
| 05 | Azure Microsegmentation (NSG/ASG) & Entra Access | — | University | Azure, Entra ID | CLD-02 | Brief coming | 🟡 |
| 06 | GCP Firewall Tags & Workload Identity | — | Analytics firm | GCP, gcloud | CLD-03 | Brief coming | 🟡 |
| 07 | Keyless CI: GitHub Actions OIDC to AWS | — | SaaS | GitHub Actions, IAM OIDC |  | Brief coming | 🟡 |
| 08 | Terraform Identity Guardrails (OPA) | — | Healthcare | Terraform, Conftest |  | Brief coming | 🟢 |
| 09 | [AWS Edge, Transit Gateway and Egress Review](labs/09-aws-edge-transit-egress-review/) | Larkspur Compute | AI inference provider | Python, Terraform | CLD-06 | Brief ready | 🟢 |

*Briefs marked "coming" are written just before I start each lab, so each lab can build on what the previous one taught.*

## Related repos
- [grc-daily-labs](https://github.com/C0nf-t/grc-daily-labs): GRC, IT audit and compliance-as-code case studies
- [network-security-automation-labs](https://github.com/C0nf-t/network-security-automation-labs) · [cloud-security-labs](https://github.com/C0nf-t/cloud-security-labs) · [zero-trust-labs](https://github.com/C0nf-t/zero-trust-labs) · [cyber-risk-labs](https://github.com/C0nf-t/cyber-risk-labs)
- Certification journeys: [CISSP](https://github.com/C0nf-t/CISSP_Journey) · [CCSP](https://github.com/C0nf-t/CCSP_Journey) · [CISM](https://github.com/C0nf-t/CISM_Journey)

## Structure
```
labs/NN-lab-name/README.md   # case study brief + my write-up
labs/NN-lab-name/fixtures/   # fictional input data (where provided)
LAB_TEMPLATE.md
```
