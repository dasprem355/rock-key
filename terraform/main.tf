resource "aws_instance" "jenkins_ec2" {
  ami           = "ami-0cdfc1e40cc5ca08a" # Amazon Linux 2 (us-east-2)
  instance_type = "t3.micro"

  tags = {
    Name = "jenkins-created-ec2"
  }
}
