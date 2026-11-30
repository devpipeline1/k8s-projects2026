aws_region = "ap-south-1"

cluster_name = "application-eks"

kubernetes_version = "1.36"

vpc_cidr = "10.10.0.0/16"

availability_zones = [
  "ap-south-1a",
  "ap-south-1b"
]

public_subnet_cidrs = [
  "10.10.1.0/24",
  "10.10.2.0/24"
]

private_subnet_cidrs = [
  "10.10.11.0/24",
  "10.10.12.0/24"
]

node_instance_type = "t3.small"

node_desired_size = 2

node_min_size = 2

node_max_size = 3

node_volume_size = 20
