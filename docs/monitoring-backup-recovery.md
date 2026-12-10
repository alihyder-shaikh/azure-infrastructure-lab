# Monitoring, Backup and Recovery

This document covers the monitoring, alerting, backup and recovery configuration implemented in the Azure infrastructure lab.

## 1. Monitoring Architecture

The monitoring implementation uses Azure Monitor and Log Analytics.

| Component | Configuration |
|---|---|
| Log Analytics | `law-portal-dev` |
| Workspace SKU | PerGB2018 |
| Retention | 30 days |
| Daily ingestion quota | 0.5 GB |
| Action Group | `ag-portal-dev-ops` |
| Notification | Email receiver |
| Diagnostic Settings | Subscription Activity Log export |

Subscription Activity Log diagnostic settings export the following categories to Log Analytics:

- Administrative
- Security
- Service Health
- Alert
- Policy

## 2. Configured Alerts

### VM CPU Metric Alert

An Azure Monitor metric alert monitors VM CPU utilization.

| Setting | Value |
|---|---|
| Metric | Percentage CPU |
| Aggregation | Average |
| Condition | Greater than 80% |
| Evaluation Frequency | 5 minutes |
| Window | 15 minutes |
| Severity | 2 |
| Action | Operations Action Group |

The alert monitors both Linux and Windows VM resources.

### VM Activity Alerts

Activity Log alerts monitor the following administrative operations:

- VM deallocation.
- VM deletion.

These alerts are scoped to the core resource group.

### Resource Health Alert

A Resource Health alert is configured to detect resources reported as:

- Degraded.
- Unavailable.

## 3. Email Notifications

An Azure Monitor Action Group is configured with an email receiver.

The notification workflow:

```mermaid
flowchart LR
    VM["Virtual Machines"] --> Monitor["Azure Monitor"]
    Monitor --> Alert["Alert Rule"]
    Alert --> Group["Action Group"]
    Group --> Email["Email Notification"]
```

**Verification:** Alert notification emails were received, confirming that the configured monitoring-to-email notification workflow was operational.

## 4. Cost Management

A monthly subscription budget is implemented through Terraform.

| Setting | Configuration |
|---|---|
| Budget | USD 10 default |
| Time Grain | Monthly |
| Actual Spending Thresholds | 50% and 80% |
| Forecast Threshold | 100% |
| Notification Contact | Configured email receiver |

These notifications provide visibility into actual and forecasted subscription spending.

## 5. VM Backup and Recovery

Azure Recovery Services Vault is used for VM-level backup.

| Setting | Configuration |
|---|---|
| Vault | `rsv-portal-dev-backup` |
| Policy | `policy-portal-dev-daily` |
| Backup Schedule | Daily |
| Backup Time | 23:00 UTC |
| Retention | 7 days |
| Redundancy | LRS |
| Protected VMs | Linux and Windows |

Both VMs are registered for backup protection.

### Recovery Verification

A VM restoration was successfully performed and verified.

This provided practical experience with VM backup configuration and recovery operations.

## 6. PostgreSQL Backup

The PostgreSQL Flexible Server uses native automated backup capabilities.

Configuration:

- PostgreSQL 16.
- Seven-day backup retention.
- Private networking.
- Public network access disabled.
- Geo-redundant backup disabled.

PostgreSQL Flexible Server supports point-in-time recovery using its native backup capabilities.

**Outstanding validation:** A point-in-time recovery operation has not yet been performed.

Recovery Services Vault provides VM-level backup. Managed database services should use their native database backup and recovery capabilities.

## 7. Further Operational Improvements

Potential improvements include:

- Regular VM and database restoration exercises.
- Documented recovery procedures and recovery objectives.
- Additional application-level monitoring and health checks.
- More granular alerting and notification routing.
- Review of Log Analytics ingestion and retention costs.
- Evaluation of geo-redundant backup requirements.