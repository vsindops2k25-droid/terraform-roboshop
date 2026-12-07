#!/bin/bash

component=$1
env=${2:-dev}

REPO_URL="https://github.com/vsindops2k25-droid/ansible-roboshop-roles_1.git"
REPO_DIR="/opt/roboshop/ansible"
ANSIBLE_DIR="ansible-roboshop-roles_1"
LOG_DIR="/var/log/roboshop"

dnf install -y ansible git python3-pip
pip3 install boto3 botocore
ansible-galaxy collection install amazon.aws

mkdir -p $REPO_DIR
mkdir -p $LOG_DIR
touch $LOG_DIR/ansible.log

cd $REPO_DIR

if [ -d $ANSIBLE_DIR ]; then
    cd $ANSIBLE_DIR
    git pull
else
    git clone $REPO_URL
    cd $ANSIBLE_DIR 
fi

ansible-playbook -i ${component}, -c local -e component=$component -e env=$env main.yaml