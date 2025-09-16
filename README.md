# EscrowX

## Overview

EscrowX is a decentralized escrow smart contract that manages project-based agreements between clients and freelancers. It handles project registration, milestone submissions, approvals, and conditional payments to ensure transparency and accountability.

## Features

* Project creation and registration
* Assignment of freelancers to projects
* Milestone submission by freelancers
* Client approval of submitted milestones
* Controlled milestone payment releases
* Project completion validation
* Read-only project and milestone detail retrieval

## Data Structures

* **project-registry**: Stores project details including client, contractor, payment terms, milestones, and status
* **milestone-registry**: Tracks milestone submissions, verification, and compensation status
* **project-counter**: Maintains incremental project IDs

## Error Codes

* **u100**: Permission denied
* **u101**: Project missing
* **u102**: Milestone missing
* **u103**: Invalid contractor
* **u104**: Milestone already verified
* **u105**: Milestone already compensated
* **u106**: Project already finished

## Key Functions

* **create-project**: Registers a new project with payment and milestone details
* **assign-freelancer**: Assigns a contractor to a project
* **submit-milestone**: Freelancer submits milestone work
* **approve-milestone**: Client verifies and approves a milestone
* **release-payment**: Client releases payment for an approved milestone
* **complete-project**: Marks a project as completed once all milestones are finished
* **get-project-details**: Retrieves project information
* **get-milestone-details**: Retrieves milestone information

## Usage Flow

1. Admin creates a project with name, specification, payment, and milestone count
2. Client assigns a freelancer to the project
3. Freelancer submits milestones for review
4. Client approves milestones and releases payments accordingly
5. Once all milestones are approved and compensated, the client marks the project as complete
