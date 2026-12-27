# Project 2: Tag-Driven Ephemeral Lab Environment Factory

| Directory | Purpose |
|---|---|
| terraform/modules/network | VPC, subnet, routing and security group |
| terraform/modules/lab_instance | EC2 instances of a lab |
| terraform/environments | Configuration and separate state for each lab |
| ansible/inventory | Tag-based EC2 dynamic inventory |
| ansible/roles | common, web, php and devops configuration |
| scripts | Provision, verify, destroy and expire labs |
| screenshots | Evidence |
| docs | Architecture diagram and notes |
| report | Final PDF report and its sources |

Generated files are kept outside the source code, in `~/lab-factory`.
