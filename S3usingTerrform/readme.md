

- **`terraform.tfvars`:** the bucket name is now **`devops-assignment1-s3-abhishek`**.
- **`main.tf`:** I added `force_destroy = true`. With that line, `terraform destroy` can delete the bucket even when it has files in it, so you don't need the S3 console for that.

`variables.tf` and `outputs.tf` didn't need any changes.

**If you use the tighter IAM policy,** it must have the same bucket name:
```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": "s3:*",
    "Resource": [
      "arn:aws:s3:::devops-assignment1-s3-abhishek",
      "arn:aws:s3:::devops-assignment1-s3-abhishek/*"
    ]
  }]
}
```

**To run it on your Windows PC (in PowerShell):**
```powershell
cd "C:\Devops Session\Assignment1\DevopsAssignments\S3usingTerrform"
aws sts get-caller-identity      # checks your AWS keys work
terraform init
terraform validate
terraform plan
terraform apply                  # type yes
aws s3 ls                        # your bucket should be listed
```

If `apply` says `BucketAlreadyExists`, someone else already has that name. Change the name in `terraform.tfvars`, for example to `devops-assignment1-s3-abhishek-1215`, and run `terraform apply` again.s