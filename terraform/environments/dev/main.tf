module "vpc" {
  source = "../../modules/vpc"

  name               = "${var.project_name}-vpc"
  cluster_name       = var.cluster_name
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones

  public_subnets   = var.public_subnets
  private_subnets  = var.private_subnets
  database_subnets = var.database_subnets

  tags = {
    Project = var.project_name
  }
}

module "iam" {
  source = "../../modules/iam"

  cluster_role_name = "${var.cluster_name}-cluster-role"
  node_role_name    = "${var.cluster_name}-node-role"

  tags = {
    Project = var.project_name
  }
}

module "eks" {
  source = "../../modules/eks"

  cluster_name       = var.cluster_name
  kubernetes_version = var.kubernetes_version

  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn

  private_subnet_ids  = module.vpc.private_subnets
  public_access_cidrs = var.public_access_cidrs

  node_instance_types = ["t3.medium"]
  node_desired_size   = 2
  node_min_size       = 1
  node_max_size       = 2
  node_disk_size      = 20

  tags = {
    Project = var.project_name
  }

  depends_on = [module.iam]
}

module "addons" {
  source = "../../modules/addons"

  cluster_name     = module.eks.cluster_name
  ebs_csi_role_arn = module.iam.ebs_csi_role_arn

  tags = {
    Project = var.project_name
  }

  depends_on = [
    module.eks,
    module.iam
  ]
}
