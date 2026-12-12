# Cost Safety: Keeping These Labs at $0

## The rules
1. **Local first.** Weeks 1, 2, 3 and 6 never touch a cloud account.
2. **Use no-charge account types, and never upgrade them.**
   | Cloud | Account type to choose | Why it's safe |
   |---|---|---|
   | AWS | **Free plan** (not Paid plan) when signing up | Uses credits only and can't bill your card unless you upgrade. Check the current terms on the signup page. |
   | Azure | **Azure free account** | Has a spending limit on by default, and resources stop instead of billing when credit runs out. |
   | GCP | **Free trial** ($300 credit) | Doesn't charge you unless you activate a full paid account. |

   If a page asks you to **"upgrade"**, **"activate full account"** or **"remove spending limit"**, the answer is **no**.
3. **Set budget alerts before anything else** (Labs 16, 21 and 23 start with this). Set them at **$0.01 and $1**, emailed to you.
4. **Time-box the cloud work.** All cloud work happens in two sprints (Week 4: AWS; Week 5: Azure/GCP). Nothing stays running between sprints.
5. **Tear down the same day.** Every 🟡 lab ends with a 🚨 teardown box. A lab isn't done until its teardown is checked off and committed.
6. **Never commit real keys.** Lab 03 installs gitleaks as a pre-commit hook. Use `aws configure sso` or short-lived credentials, never access keys stored in files in the repo.
7. **Avoid these services in these labs. They charge quickly:** NAT Gateways, EC2 instances that run for long, AWS Config continuous recording, Microsoft Sentinel ingestion, paid Defender for Cloud plans, managed Kubernetes clusters, and Elastic IPs left unattached.

## Reminder system (several layers on purpose)
| Layer | What | When |
|---|---|---|
| 1 | 🚨 Teardown box at the **top and bottom** of every cloud lab README | During the lab |
| 2 | `scripts/cost-sweep.sh`: read-only scan for leftover resources | End of every cloud lab |
| 3 | Budget alert emails at $0.01 / $1 | Automatic |
| 4 | Calendar reminders (see below) | Teardown day, +1 day, +7 days, and before each trial or credit expires |
| 5 | Phone alarm for 30 min after you start a cloud lab: "TEAR DOWN NOW" | Each cloud lab |
| 6 | Open a GitHub Issue "Teardown: Lab NN" at the start of each cloud lab and close it only after the sweep is clean | Each cloud lab |

### Calendar reminders to create
| When | Reminder |
|---|---|
| Last day of AWS sprint (Lab 20) | Run `cost-sweep.sh aws`, then disable GuardDuty and Security Hub, delete S3 buckets and the CloudTrail trail |
| AWS sprint +1 day | Check the AWS Billing dashboard: is it $0.00? |
| AWS sprint +7 days | Check AWS Billing again and run `cost-sweep.sh aws` |
| Lab 19 day +25 | GuardDuty / Security Hub 30-day trials end soon: confirm both are **disabled** in every region |
| Last day of Azure/GCP sprint (Lab 25) | Delete Azure resource groups, shut down the GCP project, run `cost-sweep.sh azure gcp` |
| Azure/GCP sprint +1 day and +7 days | Check Azure Cost Management and GCP Billing: are both $0.00? |
| Azure signup +25 days | Azure free credit expires at day 30: confirm nothing is running and do **not** upgrade |
| GCP signup +80 days | GCP trial ends at day 90: confirm the project is shut down |
| Monthly, 1st of the month | Check all three billing pages |

## Teardown checklists

### 🚨 AWS (Labs 16–20)
- [ ] GuardDuty: **disable** the detector in every region where you enabled it (`aws guardduty delete-detector`)
- [ ] Security Hub: **disable** it (`aws securityhub disable-security-hub`)
- [ ] S3: empty and delete the lab buckets
- [ ] CloudTrail: delete the lab trail and its S3 log bucket (or keep one management-events trail, which is free, if you want ongoing logs)
- [ ] IAM: delete test users, roles, policies and **all access keys** created for labs
- [ ] IAM Access Analyzer: delete any analyzers you created
- [ ] Run `./scripts/cost-sweep.sh aws` and confirm it reports nothing
- [ ] Check Billing → Bills shows $0.00
- [ ] Keep: root MFA, budget alerts

### 🚨 Azure (Labs 21–22)
- [ ] Delete every lab **resource group** (`az group delete -n <rg> --yes`)
- [ ] Remove lab Azure Policy assignments
- [ ] Defender for Cloud → Environment settings: confirm every plan is **Off** (Foundational CSPM only)
- [ ] Run `./scripts/cost-sweep.sh azure`
- [ ] Cost Management shows $0.00

### 🚨 GCP (Lab 23)
- [ ] Delete lab buckets
- [ ] Shut down the lab project (`gcloud projects delete <id>`)
- [ ] Run `./scripts/cost-sweep.sh gcp`
- [ ] Billing shows $0.00

## If you're charged anyway
1. Run `cost-sweep.sh` and delete whatever it finds.
2. Open the billing page, look up the charge by service, and delete that resource.
3. Open a billing support case. AWS, Azure and GCP will often refund small first-time charges on lab or learning accounts.
4. Write it up. A short "what I learned about cloud cost governance" note is honest portfolio content: cost governance is a FinOps and GRC skill.
