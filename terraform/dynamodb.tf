data "aws_dynamodb_table" "paintings" {
  name = var.table_name
}
