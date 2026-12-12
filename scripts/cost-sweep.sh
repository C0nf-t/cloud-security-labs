#!/usr/bin/env bash
# cost-sweep.sh: READ-ONLY scan for cloud resources that commonly cost money.
# It deletes nothing. It only lists what to tear down.
# Usage: ./scripts/cost-sweep.sh aws | azure | gcp | all  (any combination)

set -uo pipefail
FOUND=0
SKIPPED=0
warn() { echo "  ⚠️  $*"; FOUND=1; }
ok()   { echo "  ✅ $*"; }
have() { command -v "$1" >/dev/null 2>&1 || { echo "  ⏭️  $1 CLI not installed, skipping"; SKIPPED=1; return 1; }; }

sweep_aws() {
  echo "== AWS =="
  have aws || return
  aws sts get-caller-identity --query Account --output text >/dev/null 2>&1 || { echo "  ⏭️  not logged in, skipping"; SKIPPED=1; return; }
  local regions
  regions=$(aws ec2 describe-regions --query 'Regions[].RegionName' --output text 2>/dev/null)
  for r in $regions; do
    local n
    n=$(aws ec2 describe-instances --region "$r" --filters Name=instance-state-name,Values=pending,running,stopped \
        --query 'length(Reservations[].Instances[])' --output text 2>/dev/null)
    [[ "${n:-0}" != "0" ]] && warn "$r: $n EC2 instance(s)"
    n=$(aws ec2 describe-nat-gateways --region "$r" --filter Name=state,Values=available,pending \
        --query 'length(NatGateways)' --output text 2>/dev/null)
    [[ "${n:-0}" != "0" ]] && warn "$r: $n NAT gateway(s) (~\$1/day each)"
    n=$(aws ec2 describe-addresses --region "$r" --query 'length(Addresses)' --output text 2>/dev/null)
    [[ "${n:-0}" != "0" ]] && warn "$r: $n Elastic IP(s)"
    n=$(aws ec2 describe-volumes --region "$r" --query 'length(Volumes)' --output text 2>/dev/null)
    [[ "${n:-0}" != "0" ]] && warn "$r: $n EBS volume(s)"
    n=$(aws guardduty list-detectors --region "$r" --query 'length(DetectorIds)' --output text 2>/dev/null)
    [[ "${n:-0}" != "0" ]] && warn "$r: GuardDuty ENABLED (trial ends after 30 days, then billed)"
    aws securityhub describe-hub --region "$r" >/dev/null 2>&1 && warn "$r: Security Hub ENABLED (trial ends after 30 days, then billed)"
    n=$(aws configservice describe-configuration-recorders --region "$r" --query 'length(ConfigurationRecorders)' --output text 2>/dev/null)
    [[ "${n:-0}" != "0" ]] && warn "$r: AWS Config recorder exists (billed per item recorded)"
    n=$(aws accessanalyzer list-analyzers --region "$r" --query 'length(analyzers)' --output text 2>/dev/null)
    [[ "${n:-0}" != "0" ]] && warn "$r: $n IAM Access Analyzer(s) (external access is free; unused-access analyzers are paid)"
  done
  local b
  b=$(aws s3api list-buckets --query 'Buckets[].Name' --output text 2>/dev/null)
  [[ -n "$b" ]] && warn "S3 buckets: $b"
  local t
  t=$(aws cloudtrail describe-trails --query 'trailList[].Name' --output text 2>/dev/null)
  [[ -n "$t" ]] && warn "CloudTrail trails: $t (one management-events trail is free; delete extras)"
  local k
  k=$(aws iam list-users --query 'Users[].UserName' --output text 2>/dev/null)
  for u in $k; do
    local c
    c=$(aws iam list-access-keys --user-name "$u" --query 'length(AccessKeyMetadata)' --output text 2>/dev/null)
    [[ "${c:-0}" != "0" ]] && warn "IAM user $u has $c access key(s) (security risk, delete after the lab)"
  done
}

sweep_azure() {
  echo "== Azure =="
  have az || return
  az account show >/dev/null 2>&1 || { echo "  ⏭️  not logged in, skipping"; SKIPPED=1; return; }
  local rgs
  rgs=$(az group list --query '[].name' -o tsv 2>/dev/null | grep -v '^NetworkWatcherRG$')
  [[ -n "$rgs" ]] && warn "Resource groups: $(echo $rgs)"
  local n
  n=$(az resource list --query 'length(@)' -o tsv 2>/dev/null)
  [[ "${n:-0}" != "0" ]] && warn "$n resource(s) exist"
  local paid
  paid=$(az security pricing list --query "value[?pricingTier=='Standard'].name" -o tsv 2>/dev/null)
  [[ -n "$paid" ]] && warn "PAID Defender for Cloud plans ON: $(echo $paid)"
}

sweep_gcp() {
  echo "== GCP =="
  have gcloud || return
  local projects
  projects=$(gcloud projects list --filter='lifecycleState:ACTIVE' --format='value(projectId)' 2>/dev/null)
  [[ -z "$projects" ]] && { ok "no active projects"; return; }
  for p in $projects; do
    warn "Active project: $p"
    local n
    n=$(gcloud compute instances list --project "$p" --format='value(name)' 2>/dev/null | wc -l | tr -d ' ')
    [[ "$n" != "0" ]] && warn "$p: $n Compute instance(s)"
    n=$(gcloud storage buckets list --project "$p" --format='value(name)' 2>/dev/null | wc -l | tr -d ' ')
    [[ "$n" != "0" ]] && warn "$p: $n storage bucket(s)"
  done
}

targets=("$@"); [[ ${#targets[@]} -eq 0 || "${targets[0]}" == "all" ]] && targets=(aws azure gcp)
for t in "${targets[@]}"; do
  case "$t" in aws) sweep_aws;; azure) sweep_azure;; gcp) sweep_gcp;; *) echo "unknown target: $t";; esac
done

echo
if [[ $FOUND -eq 1 ]]; then
  echo "🚨 Leftover resources found. Tear them down (see COST_SAFETY.md), then re-run."; exit 1
elif [[ $SKIPPED -eq 1 ]]; then
  echo "⚠️  Some clouds were skipped (CLI missing or not logged in). Check those billing pages manually."; exit 2
else
  echo "✅ Nothing billable found. Still confirm \$0.00 on each billing page."
fi
