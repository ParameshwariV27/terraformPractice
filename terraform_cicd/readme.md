
Terraform CI/CD on GitHub Actions: summary
1. State file (S3)
Create an S3 bucket in ap-south-1 and enable versioning.
Configure the backend in main.tf (no DynamoDB needed):
hcl
terraform {
  required_version = ">= 1.11"
  backend "s3" {
    bucket       = "<your-state-bucket>"
    key          = "myapp/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
  }
}
2. Terraform code
Put main.tf, inputs.tf, terraform.tfvars and .terraform.lock.hcl in terraform_cicd/.
Keep secrets out of terraform.tfvars.
Run locally: terraform fmt, terraform init, terraform validate, terraform plan.
Add a root .gitignore: .terraform/, *.tfstate, *.tfstate.*, tfplan, crash.log.
3. AWS: OIDC provider

IAM → Identity providers → Add provider:

Type: OpenID Connect
URL: https://token.actions.githubusercontent.com
Audience: sts.amazonaws.com
4. AWS: IAM role

Create a role (e.g. gha-terraform) with a web identity trust policy:

json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
    },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
      },
      "StringLike": {
        "token.actions.githubusercontent.com:sub": "repo:ParameshwariV27/terraformPractice:*"
      }
    }
  }]
}
5. AWS: permissions policy

Create a policy and attach it to the role. It needs:

EC2 and SG actions: ec2:Describe*, RunInstances, TerminateInstances, Start/StopInstances, ModifyInstanceAttribute, CreateTags/DeleteTags, Create/DeleteSecurityGroup, and the security group rule actions (authorize, revoke and modify, ingress and egress).
State bucket: s3:ListBucket, GetObject, PutObject and DeleteObject on the bucket and bucket/*. The lock file needs PutObject and DeleteObject.
6. GitHub setup
Secret: Settings → Secrets and variables → Actions → AWS_ROLE_ARN = the role's ARN.
Environment (optional): Settings → Environments → prod → Required reviewers. This is the approval gate before apply.
Branch protection (optional): require a PR and the plan check on main. It needs a public repo or a paid plan.
7. Workflow: .github/workflows/terraform.yml

Key points:

permissions: id-token: write for OIDC.
defaults.run.working-directory: terraform_cicd.
plan job: fmt -check, init, validate, plan -out=tfplan, then the plan on the run summary and as a PR comment.
apply job: needs: plan, environment: prod, applies the saved tfplan.
Use terraform_version 1.11 or later and aws-actions/configure-aws-credentials@v4 with role-to-assume: ${{ secrets.AWS_ROLE_ARN }}.
8. Day-to-day flow
git checkout -b my-change, edit the .tf files, run terraform fmt.
Push the branch and open a PR. plan runs and the plan is posted as a comment.
Review the plan and merge. The push to main runs plan, then apply waits at the prod approval.
Open the run's Summary page, read the plan, and approve. Apply uses that exact plan.
9. Rollback

git revert <sha> on a branch, push, open a PR, check the plan, and merge. Apply brings AWS back in line with the reverted code.

10. Cleanup

terraform destroy when you finish practicing, so the EC2 doesn't keep costing money.

Common failures
Error	Cause
fmt -check exit code 3	Run terraform fmt and commit
sts:AssumeRoleWithWebIdentity denied	Trust policy sub doesn't match the repo, or the secret is wrong
No configuration files	working-directory doesn't match the folder
use_lockfile unsupported	Terraform older than 1.11
Push rejected (fetch first)	git pull --rebase, then push
