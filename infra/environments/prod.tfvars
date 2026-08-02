environment              = "prod"
location                 = "eastus"
location_short           = "eus"
vm_size                  = "Standard_D2s_v3"
storage_replication_type = "LRS"

# NOTE: left deliberately wide-open so the IaC scanner (Checkov) flags it as a finding.
# TIGHTEN to <your-public-ip>/32 before this is anything other than a teaching exercise.
mgmt_source_cidr = "0.0.0.0/0"

# `student` is NOT set here. In the pipeline it is derived from your repo name; for local runs
# set TF_VAR_student or copy environments/student.auto.tfvars.example -> student.auto.tfvars.
