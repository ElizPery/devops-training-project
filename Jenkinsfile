pipeline {
  agent {
    kubernetes {
      yaml '''
        apiVersion: v1
        kind: Pod
        metadata:
          labels:
            app: jenkins-kaniko
        spec:
          serviceAccountName: jenkins-sa
          containers:
            - name: kaniko
              image: gcr.io/kaniko-project/executor:v1.23.2-debug
              imagePullPolicy: IfNotPresent
              command:
                - sleep
              args:
                - 99d
              resources:
                requests:
                  cpu: "500m"
                  memory: "1024Mi"
                limits:
                  cpu: "1000m"
                  memory: "2048Mi"
            - name: tools
              image: alpine:3.20
              command:
                - cat
              tty: true
              resources:
                requests:
                  cpu: "100m"
                  memory: "128Mi"
                limits:
                  cpu: "500m"
                  memory: "512Mi"
    '''
    }
  }

  environment {
    ECR_REGISTRY = "${env.AWS_ACCOUNT_ID}.dkr.ecr.${env.AWS_REGION}.amazonaws.com"
    IMAGE_NAME   = 'lesson-5-ecr'
    IMAGE_TAG    = "v1.0.${BUILD_NUMBER}"
    VALUES_PATH  = 'charts/django-app/values.yaml'
    APP_CONTEXT  = 'docker/django'
    GIT_BRANCH   = 'final-project'
    GIT_REPO_URL = "${env.GIT_REPO_URL}"
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Prepare') {
      steps {
        container('tools') {
          sh 'apk add --no-cache git >/dev/null'
          script {
            def msg = sh(returnStdout: true, script: 'git log -1 --pretty=%B').trim()
            env.SKIP_CI = msg.contains('[skip ci]') ? 'true' : 'false'
          }
        }
      }
    }

    stage('Build & Push Docker Image') {
      when { expression { env.SKIP_CI != 'true' } }
      steps {
        container('kaniko') {
          sh '''
            set -eu
            /kaniko/executor \
              --context="dir://${WORKSPACE}/${APP_CONTEXT}" \
              --dockerfile="Dockerfile" \
              --destination="${ECR_REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG}" \
              --destination="${ECR_REGISTRY}/${IMAGE_NAME}:latest" \
              --cache=true
          '''
        }
      }
    }

    stage('Update Helm Chart & Push') {
      when { expression { env.SKIP_CI != 'true' } }
      steps {
        container('tools') {
          sh 'apk add --no-cache git yq openssh >/dev/null'
          withCredentials([usernamePassword(
              credentialsId: 'github-token',
              usernameVariable: 'GIT_USERNAME',
              passwordVariable: 'GITHUB_TOKEN')]) {
            sh '''
              set -eu
              git config user.email "jenkins@localhost"
              git config user.name "Jenkins CI"

              yq -i ".image.repository = \"${ECR_REGISTRY}/${IMAGE_NAME}\"" "${VALUES_PATH}"
              yq -i ".image.tag = \\"${IMAGE_TAG}\\"" "${VALUES_PATH}"

              if git diff --quiet -- "${VALUES_PATH}"; then
                echo "Tag already up to date; nothing to push."
                exit 0
              fi

              git add "${VALUES_PATH}"
              git commit -m "ci: bump image tag to ${IMAGE_TAG} [skip ci]"

              set +x
              REPO_PATH=$(printf '%s' "${GIT_REPO_URL}" | sed -e 's#^https://##')
              git push "https://${GIT_USERNAME}:${GITHUB_TOKEN}@${REPO_PATH}" "HEAD:${GIT_BRANCH}"
              set -x
            '''
          }
        }
      }
    }
  }

  post {
    success {
      script {
        if (env.SKIP_CI == 'true') {
          echo "No app changes to build (skip ci commit). Nothing pushed."
        } else {
          echo "Pipeline OK. Image ${ECR_REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG} pushed; Argo CD will sync."
        }
      }
    }
    failure {
      echo "Pipeline failed. Check the stage logs above."
    }
    always {
      cleanWs()
    }
  }
}