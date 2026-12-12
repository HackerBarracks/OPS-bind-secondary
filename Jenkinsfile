// OPS300 Assignment 1 - build the bind-secondary image and push it to the private registry.
// Runs only on an agent labelled "podman" (c1); the controller has 0 executors.
pipeline {
    agent { label 'podman' }

    // Check GitHub for new commits every 2 minutes and build when one appears
    triggers {
        pollSCM('H/2 * * * *')
    }

    options {
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    environment {
        REGISTRY = 'registry.assign.ajarrah.300.ops:5000'
        IMAGE    = "${REGISTRY}/bind-secondary"
    }

    stages {
        stage('Build') {
            steps {
                script {
                    env.SHORT_SHA = env.GIT_COMMIT.take(7)
                }
                sh 'podman build --pull=newer -t "$IMAGE:$BUILD_NUMBER" -t "$IMAGE:$SHORT_SHA" .'
            }
        }

        stage('Push') {
            steps {
                // Registry login comes from the Jenkins credential "registry-creds", never from this file
                withCredentials([usernamePassword(credentialsId: 'registry-creds',
                                                  usernameVariable: 'REG_USER',
                                                  passwordVariable: 'REG_PASS')]) {
                    sh 'printf "%s" "$REG_PASS" | podman login --username "$REG_USER" --password-stdin "$REGISTRY"'
                    sh 'podman push "$IMAGE:$BUILD_NUMBER"'
                    sh 'podman push "$IMAGE:$SHORT_SHA"'
                }
            }
        }
    }

    post {
        always {
            sh 'podman logout "$REGISTRY" || true'
        }
    }
}
