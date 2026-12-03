resource "yandex_vpc_network" "this" {
  name      = "hotel-${var.env}-vpc"
  folder_id = var.folder_id
}

# ---------- NAT Gateway: выход в интернет для приватных подсетей ----------
resource "yandex_vpc_gateway" "nat" {
  name      = "hotel-${var.env}-nat"
  folder_id = var.folder_id
  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "private" {
  name       = "hotel-${var.env}-private-rt"
  folder_id  = var.folder_id
  network_id = yandex_vpc_network.this.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat.id
  }
}

# ---------- Подсети ----------
resource "yandex_vpc_subnet" "public" {
  count          = length(var.zones)
  name           = "hotel-${var.env}-public-${substr(var.zones[count.index], -1, 1)}"
  folder_id      = var.folder_id
  zone           = var.zones[count.index]
  network_id     = yandex_vpc_network.this.id
  v4_cidr_blocks = [var.public_cidrs[count.index]]
}

resource "yandex_vpc_subnet" "private" {
  count          = length(var.zones)
  name           = "hotel-${var.env}-private-${substr(var.zones[count.index], -1, 1)}"
  folder_id      = var.folder_id
  zone           = var.zones[count.index]
  network_id     = yandex_vpc_network.this.id
  v4_cidr_blocks = [var.private_cidrs[count.index]]
  route_table_id = yandex_vpc_route_table.private.id
}
