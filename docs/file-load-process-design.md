# File load process design

*The same text as `documents/File Load Process Design.docx`, so it can be read on GitHub.*

Private equity case study | Proposed business process

Purpose: Collect the client’s regularly provided investment data file, check and load accepted data, and inform those responsible of the outcome. This is a proposed process, not an automated solution that has been implemented.

## 1. Agree Ownership and Delivery

The delivery team and the client agree the file owner, authorised users, accessible delivery location, expected delivery frequency and file format. They also agree the support contact, escalation route and retention period. The file owner is responsible for correcting and resubmitting the file; the agreed support contact investigates load failures.

## 2. Receive and register the file

Record the name, source, receipt time and a unique load reference when a file is delivered. Keep original files securely for traceability. Check if the same file has been processed to avoid accidental duplicate processing and follow the agreed procedure for corrections and resubmissions.

## 3. Validate before loading

Check that the file opens and contains the agreed sheets, columns and format. Validate identifiers, dates, amounts, transaction types and statuses, and check for missing records or duplicates. Check that the GUIDs can be matched and check the investor point changes and their effective totals against an agreed tolerance. Highlight any unusual values or errors to review rather than making undocumented changes. Agree whether a failed record rejects the whole file or whether valid rows can be processed separately. For each exception, record the file, load reference, issue, affected row or field where available, and action required. If rejected, the record cannot be reported as having been loaded successfully.

## 4. Load and reconcile

Load accepted records into the database, compare accepted and loaded row counts and relevant control totals, and investigate any differences. Retain pending transactions in the source record and use only posted transactions for allocation reporting. Record the load outcome as either successful, partially successful, or not successful according to the rules that have been agreed upon.

## 5. Notify, correct and reprocess

Inform the users involved of the outcome. If there is a failure, give the load reference, file name, issue, affected records, and the actions required without revealing sensitive information. Escalate any issues using the agreed method.

The owner should review errors, correct and resubmit the file or request an agreed reprocessing action. Keep a history for the original file, decisions, corrections, and reattempts. Confirm that a retry cannot duplicate a previous successful load.

## 6. Decisions to confirm with the client

Agree the delivery schedule, owners, access requirements, file saving and retention, and escalations. Confirm transaction identifiers, expected investor point totals and tolerance values, rounding, and whether a failed record rejects the whole file.
