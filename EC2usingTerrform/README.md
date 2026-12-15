# Create the Smallest EC2 Instance Using Terraform

This guide creates one **t4g.nano** EC2 instance (the smallest type: 2 vCPU, 0.5 GB RAM, ARM) running **Amazon Linux 2023** in **ap-south-1 (Mumbai)**, using Terraform from a Windows PC.

What Terraform creates:

- 1 × EC2 instance (`t4g.nano`) in your default VPC, with a public IP
- Encrypted 8 GB gp3 root disk, IMDSv2 required
- 1 × security group that allows SSH (port 22) **only from your IP**

---

## Project files

Put these files in one folder, for example:

```
C:\Devops Session\Assignment1\DevopsAssignments\EC2usingTerraform\
├── main.tf            # provider, AMI lookup, security group, EC2 instance
├── variables.tf       # input variables
├── outputs.tf         # instance ID, public IP, SSH command
├── terraform.tfvars   # your values (edit this)
└── README.md          # this file
```

> Keep this in a **separate folder** from the S3 project. Both use the same file names.

---

## Prerequisites

| Need | Check command |
|---|---|
| AWS CLI installed | `aws --version` |
| Terraform installed | `terraform -version` |
| AWS credentials configured | `aws sts get-caller-identity` |

If these are not done yet:

```powershell
winget install Amazon.AWSCLI
winget install Hashicorp.Terraform
# close and reopen PowerShell, then:
aws configure
#   AWS Access Key ID:     <your key>
#   AWS Secret Access Key: <your secret>
#   Default region name:   ap-south-1
#   Default output format: json
```

---

## Step 1: Give the IAM user EC2 permissions

The IAM user whose keys you used in `aws configure` needs:

- `AmazonEC2FullAccess`: create the instance and security group
- `AmazonSSMReadOnlyAccess`: Terraform reads the latest Amazon Linux AMI ID from SSM

Console: **IAM → Users → your user → Add permissions → Attach policies directly** → tick both → **Add permissions**.

Or from the command line (needs admin credentials):

```powershell
aws iam attach-user-policy --user-name terraform --policy-arn arn:aws:iam::aws:policy/AmazonEC2FullAccess
aws iam attach-user-policy --user-name terraform --policy-arn arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess
```

---

## Step 2: Create a key pair (for SSH)

Create it from the command line (no UI needed):

```powershell
cd "C:\Devops Session\Assignment1\DevopsAssignments\EC2usingTerraform"

aws ec2 create-key-pair `
  --key-name abhishek-key `
  --key-type ed25519 `
  --region ap-south-1 `
  --query "KeyMaterial" --output text | Out-File -Encoding ascii abhishek-key.pem
```

Lock the file so only you can read it. SSH refuses keys that other users can read:

```powershell
icacls abhishek-key.pem /inheritance:r
icacls abhishek-key.pem /grant:r "$($env:USERNAME):(R)"
```

> Do **not** commit `abhishek-key.pem` to Git. Add `*.pem` to `.gitignore`.

---

## Step 3: Find your public IP

```powershell
(Invoke-RestMethod https://checkip.amazonaws.com).Trim()
```

Example output: `49.36.12.34`. Add `/32` to the end to get `49.36.12.34/32`.

---

## Step 4: Edit `terraform.tfvars`

```hcl
aws_region       = "ap-south-1"
instance_name    = "tiny-ec2-abhishek"
instance_type    = "t4g.nano"       # smallest; t3.micro if you want x86
architecture     = "arm64"          # must be x86_64 if instance_type is t3.* or t2.*
key_name         = "abhishek-key"   # the key pair from Step 2
allowed_ssh_cidr = "49.36.12.34/32" # YOUR IP from Step 3 + /32
environment      = "dev"
```

**`instance_type` and `architecture` must match:**

| instance_type | architecture |
|---|---|
| `t4g.nano`, `t4g.micro` | `arm64` |
| `t3.nano`, `t3.micro`, `t2.micro` | `x86_64` |

---

## Step 5: Run Terraform

```powershell
cd "C:\Devops Session\Assignment1\DevopsAssignments\EC2usingTerraform"

terraform init       # downloads the AWS provider
terraform fmt        # tidies formatting
terraform validate   # checks for mistakes; expect "Success! The configuration is valid."
terraform plan       # preview; expect "Plan: 4 to add, 0 to change, 0 to destroy."
terraform apply      # type: yes
```

When it finishes you will see something like:

```
Outputs:

instance_id = "i-0abc123def4567890"
public_ip   = "13.233.45.67"
ssh_command = "ssh -i abhishek-key.pem ec2-user@13.233.45.67"
```

---

## Step 6: Check that the instance is running

```powershell
aws ec2 describe-instances `
  --filters "Name=tag:Name,Values=tiny-ec2-abhishek" `
  --query "Reservations[].Instances[].[InstanceId,InstanceType,State.Name,PublicIpAddress]" `
  --output table
```

State should be `running`.

---

## Step 7: Connect with SSH

Wait about 30–60 seconds after `apply` for the instance to boot, then:

```powershell
terraform output -raw ssh_command
ssh -i abhishek-key.pem ec2-user@<public_ip>
```

Type `yes` the first time it asks about the host fingerprint. Inside the instance:

```bash
uname -m      # aarch64 (ARM)
free -h       # ~0.5 GB RAM
exit
```

---

## Step 8: Delete everything (stop the cost)

```powershell
terraform destroy    # type: yes
```

Optionally delete the key pair too:

```powershell
aws ec2 delete-key-pair --key-name abhishek-key --region ap-south-1
Remove-Item abhishek-key.pem
```

> A running `t4g.nano` costs a few dollars a month. Always destroy it when you're done practising.

---

## Common errors

| Error | Cause | Fix |
|---|---|---|
| `No valid credential sources found` | AWS CLI not configured | Run `aws configure`, then `aws sts get-caller-identity` |
| `UnauthorizedOperation` | IAM user lacks EC2 permissions | Attach `AmazonEC2FullAccess` (Step 1) |
| `AccessDeniedException ... ssm:GetParameter` | Missing SSM read access | Attach `AmazonSSMReadOnlyAccess` (Step 1) |
| `InvalidKeyPair.NotFound` | `key_name` wrong, or key made in another region | Check the name with `aws ec2 describe-key-pairs --region ap-south-1` |
| `The architecture 'arm64' of the specified instance type does not match...` | `instance_type` and `architecture` don't match | See the table in Step 4 |
| `no default VPC found` / `VPCIdNotSpecified` | Account has no default VPC in this region | `aws ec2 create-default-vpc --region ap-south-1` |
| SSH `Connection timed out` | Your IP changed, or `allowed_ssh_cidr` is wrong | Redo Step 3, update `terraform.tfvars`, run `terraform apply` |
| SSH `UNPROTECTED PRIVATE KEY FILE` | `.pem` file readable by others | Run the `icacls` commands in Step 2 |
| SSH `Permission denied (publickey)` | Wrong user or wrong key | The user is `ec2-user`; use the `.pem` from Step 2 |

---

## Quick reference

```powershell
terraform init       # first time / after provider changes
terraform plan       # preview changes
terraform apply      # create / update
terraform output     # show outputs again
terraform destroy    # delete everything
```
