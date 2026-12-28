resource "local_file" "private_key" {
  content         = tls_private_key.ssh_key.private_key_openssh
  filename        = "${path.module}/id_ed25519"
  file_permission = "0600"
}

output "public_ip" {
  description = "Public IP address of the VPS"
  value       = oci_core_instance.vps.public_ip
}
