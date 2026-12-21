resource "aws_vpc" "mainvpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    name = "network"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.mainvpc.id

  tags = {
    name = "network"
  }
}

resource "aws_eip" "eip" {
  domain = "vpc"

  tags = {
    name = "network"
  }
}

resource "aws_subnet" "public_subnet" {
  cidr_block = cidrsubnet("10.0.0.0/24", data.aws_availability_zone.zones[0])
  vpc_id     = aws_vpc.mainvpc.id

  tags = {
    name = "network"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.mainvpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    name = "network"
  }
}

resource "aws_route_table_association" "pubrt_sub_association" {
  route_table_id = aws_route_table.public_rt.id
  subnet_id      = aws_subnet.public_subnet.id
}

resource "aws_nat_gateway" "natgw" {
  subnet_id     = aws_subnet.public_subnet.id
  allocation_id = aws_eip.eip.id

  tags = {
    name = "network"
  }
}

resource "aws_subnet" "private_subnet" {
  cidr_block = cidrsubnet("10.0.1.0/24", data.aws_availability_zone.zones[1])
  vpc_id     = aws_vpc.mainvpc.id

  tags = {
    name = "network"
  }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.mainvpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.natgw.id
  }

  tags = {
    name = "network"
  }
}

resource "aws_route_table_association" "privatert_sub_association" {
  route_table_id = aws_route_table.private_rt.id
  subnet_id      = aws_subnet.private_subnet.id
}

resource "aws_subnet" "db_subnet" {
  cidr_block = cidrsubnet("10.0.3.0/24", data.aws_availability_zone.zones[2])
  vpc_id     = aws_vpc.mainvpc.id

  tags = {
    name = "network"
  }
}

resource "aws_route_table" "db_sub_rt" {
  vpc_id = aws_vpc.mainvpc.id


  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.natgw.id
  }

  tags = {
    name = "network"
  }
}

resource "aws_route_table_association" "dbrt_sub_association" {
  route_table_id = aws_route_table.db_sub_rt.id
  subnet_id      = aws_subnet.db_subnet.id
}

resource "aws_db_subnet_group" "db_subnet_group" {
  subnet_ids = [aws_subnet.db_subnet.id, aws_subnet.private_subnet.id]

  tags = {
    name = "network"
  }
}
