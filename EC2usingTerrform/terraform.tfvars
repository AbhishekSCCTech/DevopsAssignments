aws_region       = "ap-south-1"
instance_name    = "tiny-ec2"
instance_type    = "t4g.nano" # smallest; t3.micro if you want x86 or free-tier credits
architecture     = "arm64"    # must be x86_64 if instance_type is t3.* or t2.*
key_name         = "my-key"   # an existing key pair in this region, or remove this line
allowed_ssh_cidr = "0.0.0.0/32" # change to YOUR public IP, e.g. "203.0.113.10/32"
