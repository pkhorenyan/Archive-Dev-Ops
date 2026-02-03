provider "aws" {
    region = "eu-north-1"

}

variable "subnet_cidr_block" {
    description = "subnet cidr block"
    default = "10.0.10.0/24"
    type = string
}

variable "cidr_blocks" {
    description = "cidr blocks for vpc and subnets"
    type = list(string)
}

variable "vpc_cidr_block" {
    description = "vpc cidr block"
}

resource "aws_vpc" "development_vpc" {
    cidr_block = var.vpc_cidr_block
    # cidr_block = var.cidr_blocks[0]

    tags = {
        Name = "Terraform Test vpc"
        Owner = "Pavel K."
    }
}

resource "aws_subnet" "dev-subnet-1" {
    vpc_id = aws_vpc.development_vpc.id
    cidr_block = var.subnet_cidr_block
    # cidr_block = var.cidr_blocks[1]
    availability_zone = "eu-north-1a"
    
    tags = {
        Name = "Terraform subnet dev-1"
    }
}

# data "aws_vpc" "existing_vpc" {
#     default = true
# }

# resource "aws_subnet" "dev-subnet-2" {
#     vpc_id = data.aws_vpc.existing_vpc.id
#     cidr_block = "172.31.48.0/20"
#     availability_zone = "eu-north-1a"    

#     tags = {
#         Name = "Terraform subnet dev-2"
#     }
# }

# output "default-vpc-id" {
#     value = data.aws_vpc.existing_vpc.id
# }