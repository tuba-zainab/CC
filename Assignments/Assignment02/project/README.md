# Assignment 02: Multi-Tier Web Stack with Terraform and Nginx

## Architecture
```mermaid
flowchart TD
  C[Client] -->|HTTPS 443| I[Internet Gateway] --> N[Nginx proxy]
  N -->|HTTP 80| W1[web-1 primary]
  N -->|HTTP 80| W2[web-2 primary]
  N -->|HTTP 80| W3[web-3 backup]
```

## Prerequisites
AWS CLI, Terraform, AWS credentials, an ed25519 SSH key, region ap-southeast-1.

## Deployment
1. `cp terraform.tfvars.example terraform.tfvars` and edit the values
2. `terraform init`
3. `terraform validate`
4. `terraform plan -out=assignment02.tfplan`
5. `terraform apply assignment02.tfplan`

## Networking
The VPC is defined in the root `main.tf`. Its ID and default route table ID are
passed to the networking module. The module creates the public subnet and Internet
Gateway, and adds a 0.0.0.0/0 route to the VPC main route table, which the subnet uses.

## Modules
| Module | Inputs | Outputs |
|---|---|---|
| networking | vpc_id, default_route_table_id, subnet_cidr_block, availability_zone, env_prefix | vpc_id, subnet_id, igw_id, route_table_id |
| security | vpc_id, env_prefix, my_ip | nginx_sg_id, backend_sg_id |
| webserver | env_prefix, instance_name, instance_type, ami_id, availability_zone, subnet_id, security_group_id, public_key, script_path, instance_suffix, common_tags | instance_id, public_ip, private_ip |

## Security groups
| Group | SSH 22 | Web | Outbound |
|---|---|---|---|
| Nginx | Codespace IP /32 | 80 and 443 from anywhere | All |
| Backend | Codespace IP /32 | 80 from the Nginx group only | All |

## Backend configuration
The upstream block in `/etc/nginx/nginx.conf` uses private IPs. web-1 and web-2
are primaries and web-3 is marked `backup`.

## Tests
- Load balancing between web-1 and web-2
- Cache MISS followed by HIT
- Failover to web-3
- TLS certificate, security headers and HTTP redirect
- Custom 404 and 502 pages
- Rate limiting (HTTP 429)
- Health monitoring with `scripts/health-check.sh`

## Log locations
- `/var/log/nginx/access.log`
- `/var/log/nginx/error.log`
- `/var/log/cloud-init-output.log`
- `~/backend-health.log`

## Troubleshooting
- 502: check `nginx -t`, the private IPs, the security group and `httpd` status.
- SSH timeout: the Codespace IP may have changed, so apply Terraform again.
- Certificate error: check that the Nginx public IP matches the certificate.

## Backup test and limitations
The backup test shows that web-3 serves requests when both primaries are down.
The single Nginx proxy and single Availability Zone are still single points of failure.