#!/bin/bash
set -e

# If a JENKINS_URL and JENKINS_AGENT_SECRET and JENKINS_AGENT_NAME env vars are provided,
# start the agent in JNLP (inbound) mode:
if [ -n "$JENKINS_URL" ] && [ -n "$JENKINS_AGENT_SECRET" ] && [ -n "$JENKINS_AGENT_NAME" ]; then
  echo "Starting JNLP agent to ${JENKINS_URL} as ${JENKINS_AGENT_NAME}"
  java -jar /usr/share/jenkins/agent.jar -jnlpUrl "${JENKINS_URL}/computer/${JENKINS_AGENT_NAME}/slave-agent.jnlp" -secret "$JENKINS_AGENT_SECRET" -workDir "/home/jenkins"
else
  # fallback: run whatever the base image would normally run (should connect via JNLP launched by controller)
  /usr/local/bin/jenkins-agent
fi
