# AWS k3s Terraform demo

Terraform creates a VPC and a single Ubuntu `t3.small` EC2 instance. Cloud-init installs k3s and deploys three Nginx replicas serving **Hello Deutsche Telekom!** on port `30080`.

This is a demo, not a highly available cluster: all replicas run on one node. The website is publicly accessible over HTTP by default. There is no inbound SSH; administration uses AWS Systems Manager Session Manager.

## Prerequisites

- WSL with Terraform, AWS CLI v2.32.0 or later, and curl.
- AWS credentials with permissions for the EC2, VPC and IAM resources in the plan, including `iam:PassRole`.
- An AWS region available to your account. The examples below use `eu-north-1` (Stockholm); change it consistently if your account uses another region.

For the newer AWS project-based experience, sign in from WSL:

```bash
aws login --profile telekom-demo --remote
export AWS_PROFILE=telekom-demo
aws sts get-caller-identity
```

Keep credentials outside the repository. Other AWS authentication methods, such as IAM Identity Center, also work with a configured profile.

## Deploy

Run from the project directory in WSL:

```bash
terraform init
terraform validate
terraform plan -var="aws_region=eu-north-1" -out=demo.tfplan
terraform apply demo.tfplan
terraform output -raw website_url
```

Review the plan before applying it. Applying a saved plan does not prompt for confirmation. The plan file and Terraform state may contain sensitive data; do not share or commit them.

The EC2 instance is created before cloud-init finishes. Wait a few minutes, then open the output URL. To restrict website access, set `web_allowed_cidrs` to your public IPv4 CIDR before planning; the default is `0.0.0.0/0`.

## Inspect

Connect through Session Manager in the AWS console, or use the AWS CLI with the [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html):

```bash
aws ssm start-session \
  --target "$(terraform output -raw instance_id)" \
  --region "$(terraform output -raw aws_region)"
```

On the instance:

```bash
sudo tail -n 100 /var/log/cloud-init-output.log
sudo k3s kubectl get nodes
sudo k3s kubectl get deployment,pods,service -o wide
```

The deployment should show three ready replicas. If it is not ready, inspect the cloud-init log. Session Manager registration may also take a few minutes.

## Cost and cleanup

EC2, public IPv4, EBS and data transfer can consume AWS credits or incur charges depending on the account plan. Check your account's billing and credit balance. Stopping EC2 does not remove all charges.

After the demo, remove the resources using the same profile, region, working directory and state:

```bash
terraform destroy -var="aws_region=eu-north-1"
```

Review the plan and confirm. Keep the local state until destruction succeeds, including after a partial apply failure. Do not copy the repository without its state and then apply or destroy as if it represented the existing deployment.
