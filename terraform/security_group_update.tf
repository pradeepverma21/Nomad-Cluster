resource "aws_security_group_rule" "nomad_client_http" {
  type              = "ingress"
  from_port         = 8080
  to_port           = 8080
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.nomad_client.id
  description       = "HTTP application access"
}
