# Evidence checklist — fill only with real evidence

Use screenshots from your own AWS account. Do not use diagrams or expected outputs as proof of deployment.

- [ ] Cover page: student name, batch, project title, Region, completion date
- [ ] VPC A and VPC B details with actual VPC IDs and CIDRs
- [ ] Three subnet details and subnet-to-route-table associations
- [ ] Internet gateway attached to VPC A
- [ ] Three route tables showing local, IGW and peering routes
- [ ] Peering connection showing Active and actual `pcx-` ID
- [ ] Security group inbound rules
- [ ] EC2 inventory showing bastion public IP and private-only App-A/App-B
- [ ] Baseline failed ping before peering routes
- [ ] Forward ping success App-A -> App-B
- [ ] Reverse ping success App-B -> App-A
- [ ] SSH to App-B through bastion
- [ ] Controlled ICMP rule removal failure and restoration success
- [ ] Cleanup evidence and learning summary

For each screenshot, add: screenshot number, AWS resource/host, test performed, observed result, date/time.
