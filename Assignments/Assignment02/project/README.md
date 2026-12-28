# Assignment 02 — Multi-Tier Web Stack with Terraform and Nginx

## 1. Project Overview

This project deploys a multi-tier web architecture on AWS using Terraform.
It includes one Nginx reverse proxy/load balancer and three Apache backend
servers.

## 2. Architecture

```text
                 Internet
                    |
                    |
              Nginx Server
             (Public Subnet)
                    |
             Reverse Proxy
                    |
          ---------------------
          |         |         |
        web-1     web-2     web-3
       Apache    Apache    Apache
       Primary   Primary   Backup
          |
       AWS VPC
      10.0.0.0/16
