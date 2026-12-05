"""Journalise les findings GuardDuty et envoie un résumé par SNS."""

import json
import logging
import os

import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

sns = boto3.client("sns")
TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]


def lambda_handler(event, context):
    finding = event["detail"]

    # Conserve le finding complet dans CloudWatch Logs.
    logger.info(json.dumps({
        "event": "guardduty_finding_received",
        "event_id": event.get("id"),
        "finding": finding,
    }, ensure_ascii=False))

    resource = finding.get("resource") or {}
    instance = resource.get("instanceDetails") or {}

    summary = {
        "finding_id": finding.get("id"),
        "type": finding.get("type"),
        "severity": finding.get("severity"),
        "title": finding.get("title"),
        "description": finding.get("description"),
        "account": finding.get("accountId"),
        "region": finding.get("region") or event.get("region"),
        "resource_type": resource.get("resourceType"),
        "instance_id": instance.get("instanceId"),
        "updated_at": finding.get("updatedAt"),
    }

    message = (
        "AWS Cloud Security Lab - Alerte GuardDuty\n\n"
        + json.dumps(summary, indent=2, ensure_ascii=False)
    )

    # Une erreur SNS est remontée pour permettre les nouvelles tentatives.
    response = sns.publish(
        TopicArn=TOPIC_ARN,
        Subject="AWS Lab - Alerte GuardDuty",
        Message=message,
    )

    logger.info(json.dumps({
        "event": "sns_notification_published",
        "finding_id": finding.get("id"),
        "sns_message_id": response["MessageId"],
    }))

    return {
        "finding_id": finding.get("id"),
        "sns_message_id": response["MessageId"],
    }