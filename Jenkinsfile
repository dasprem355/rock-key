pipeline {
    agent any

    options {
        // Prevent two Terraform runs from modifying the same infrastructure simultaneously.
        disableConcurrentBuilds()
    }

    environment {
        S3_BUCKET = 'my-jenkins-artifacts-bucket-s3'
        AWS_REGION = 'ap-south-1'
        AWS_DEFAULT_REGION = 'ap-south-1'
        TF_IN_AUTOMATION = 'true'
    }

    parameters {
        choice(
            name: 'ACTION',
            choices: ['apply', 'destroy'],
            description: 'Select apply to create/update resources or destroy to delete resources.'
        )
    }

    stages {
        stage('Verify AWS Credentials') {
            steps {
                sh '''
                    set -eu
                    echo "Checking AWS CLI..."
                    command -v aws
                    echo "Checking Terraform..."
                    command -v terraform
                    echo "Verifying AWS IAM role authentication..."
                    aws sts get-caller-identity --output json
                    echo "AWS authentication successful."
                '''
            }
        }

        stage('Terraform Init') {
            steps {
                dir('terraform') {
                    sh '''
                        set -eu
                        terraform init -input=false -no-color
                    '''
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                dir('terraform') {
                    sh '''
                        set -eu
                        terraform validate -no-color
                    '''
                }
            }
        }

        stage('Terraform Plan and Apply') {
            when {
                expression {
                    params.ACTION == 'apply'
                }
            }
            steps {
                dir('terraform') {
                    sh '''
                        set -eu
                        echo "Generating Terraform execution plan..."
                        terraform plan \
                            -input=false \
                            -no-color \
                            -out=tfplan

                        echo "Applying the reviewed Terraform plan..."
                        terraform apply \
                            -input=false \
                            -no-color \
                            -auto-approve \
                            tfplan

                        echo "Terraform apply completed successfully."
                    '''
                }
            }
        }

        stage('Terraform Destroy') {
            when {
                expression {
                    params.ACTION == 'destroy'
                }
            }
            steps {
                dir('terraform') {
                    sh '''
                        set -eu
                        echo "WARNING: Destroying Terraform-managed infrastructure."
                        terraform destroy \
                            -input=false \
                            -no-color \
                            -auto-approve

                        echo "Terraform destroy completed successfully."
                    '''
                }
            }
        }

        stage('Upload Terraform Code to S3') {
            when {
                expression {
                    params.ACTION == 'apply'
                }
            }
            steps {
                dir('terraform') {
                    sh '''
                        set -eu
                        echo "Uploading Terraform source code to S3..."
                        aws s3 cp . \
                            "s3://${S3_BUCKET}/terraform-
code/" \
                            --recursive \
                            --exclude ".terraform/" \
                            --exclude ".git/" \
                            --exclude ".tfstate" \
                            --exclude ".tfstate." \
                            --exclude "tfplan" \
                            --exclude ".tfvars" \
                            --exclude ".tfvars.json" \
                            --exclude ".pem" \
                            --exclude ".key" \
                            --exclude ".p12" \
                            --exclude ".pfx"

                        echo "Terraform source code uploaded successfully."
                    '''
                }
            }
        }
    }

    post {
        always {
            // Remove the local Terraform plan file.
            sh 'rm -f terraform/tfplan'
        }

        success {
            echo 'Pipeline finished successfully! Sending success notification...'

            emailext(
                to: 'dasprem355@gmail.com',
                subject: "[JENKINS SUCCESS] ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """
JENKINS BUILD SUCCESS

Your Terraform Jenkins pipeline completed successfully.

Job Name: ${env.JOB_NAME}
Build Number: ${env.BUILD_NUMBER}
Build Status: ${currentBuild.currentResult}
Selected Action: ${params.ACTION}

AWS Region: ${env.AWS_REGION}

Build URL:
${env.BUILD_URL}

Congratulations! All pipeline stages completed successfully.

Regards,
Jenkins CI/CD Server
"""
            )
        }

        failure {
            echo 'Pipeline failed. Sending failure notification...'

            emailext(
                to: 'dasprem355@gmail.com',
                subject: "[JENKINS FAILED] ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """
JENKINS BUILD FAILURE

Your Terraform Jenkins pipeline has failed.

Job Name: ${env.JOB_NAME}
Build Number: ${env.BUILD_NUMBER}
Build Status: ${currentBuild.currentResult}
Selected Action: ${params.ACTION}

AWS Region: ${env.AWS_REGION}

Build URL:
${env.BUILD_URL}

Console Output:
${env.BUILD_URL}console

Please open the console output to investigate the failure.

Regards,
Jenkins CI/CD Server
"""
            )
        }

        aborted {
            echo 'Pipeline was aborted.'
        }
    }
}