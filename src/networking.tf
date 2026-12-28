# Private network that contains everything else
resource "oci_core_vcn" "main" {
  compartment_id = var.compartment_id
  display_name   = "free-vps-vcn"
  cidr_blocks    = ["10.0.0.0/16"]
  dns_label      = "freevps"
}

# Connects the VCN to the internet
resource "oci_core_internet_gateway" "main" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "free-vps-igw"
}

# Sends outbound traffic through the gateway
resource "oci_core_route_table" "public" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "free-vps-public-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.main.id
  }
}

# Where the instance gets its private and public IPs
resource "oci_core_subnet" "main" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "free-vps-public-subnet"
  cidr_block     = "10.0.1.0/24"
  dns_label      = "public"
  route_table_id = oci_core_route_table.public.id
}
