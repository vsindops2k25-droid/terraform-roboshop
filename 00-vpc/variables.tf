variable "cidr_block"  {
    type = string
    default = "10.0.0.0/16"
    }

variable "project_name" {
    type = string
    default = "roboshop"
    }

variable "environment" {
    type = string
    default = "dev"
}

variable "vpc_tags" {
    default = {
        purpose = "Roboshop VPC"
        DontDelete = true
    }
}

variable "public_subnet_cidrs" {
    default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
    default = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "database_subnet_cidrs" {
    default = ["10.0.16.0/24", "10.0.17.0/24"]
}