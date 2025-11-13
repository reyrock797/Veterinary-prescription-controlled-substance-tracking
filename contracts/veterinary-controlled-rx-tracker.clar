;; Veterinary Controlled Substance Tracking Smart Contract
;; Document controlled prescriptions, maintain DEA logs, track inventory, prevent diversion, and ensure regulatory compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-prescription (err u102))
(define-constant err-insufficient-inventory (err u103))
(define-constant err-prescription-not-found (err u104))
(define-constant err-duplicate-prescription (err u105))
(define-constant err-invalid-quantity (err u106))
(define-constant err-user-not-found (err u107))
(define-constant err-inventory-not-found (err u108))

;; Data Variables
(define-data-var prescription-nonce uint u0)
(define-data-var dea-log-nonce uint u0)
(define-data-var alert-threshold uint u100)

;; User role definitions
(define-constant role-veterinarian u1)
(define-constant role-administrator u2)
(define-constant role-technician u3)

;; Data Maps
(define-map prescriptions
    uint
    {
        patient-id: (string-ascii 50),
        patient-name: (string-ascii 100),
        drug-name: (string-ascii 100),
        drug-schedule: uint,
        quantity: uint,
        prescriber: principal,
        prescriber-dea: (string-ascii 20),
        date-prescribed: uint,
        date-dispensed: uint,
        is-dispensed: bool,
        notes: (string-ascii 500)
    }
)

(define-map dea-logs
    uint
    {
        transaction-type: (string-ascii 20),
        drug-name: (string-ascii 100),
        quantity: uint,
        balance-after: uint,
        timestamp: uint,
        responsible-party: principal,
        reference-id: uint,
        notes: (string-ascii 300)
    }
)

(define-map inventory
    (string-ascii 100)
    {
        current-stock: uint,
        reorder-point: uint,
        last-updated: uint,
        expiration-date: uint,
        lot-number: (string-ascii 50),
        updated-by: principal
    }
)

(define-map authorized-users
    principal
    {
        role: uint,
        dea-number: (string-ascii 20),
        name: (string-ascii 100),
        is-active: bool,
        authorized-date: uint
    }
)

(define-map suspicious-activities
    uint
    {
        activity-type: (string-ascii 100),
        user: principal,
        timestamp: uint,
        details: (string-ascii 500),
        reviewed: bool
    }
)

;; Authorization check functions
(define-read-only (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-read-only (is-authorized-user (user principal))
    (match (map-get? authorized-users user)
        user-data (get is-active user-data)
        false
    )
)

(define-read-only (has-role (user principal) (required-role uint))
    (match (map-get? authorized-users user)
        user-data (and (get is-active user-data) (is-eq (get role user-data) required-role))
        false
    )
)

;; Public Functions

;; Authorize a new user
(define-public (authorize-user (user principal) (role uint) (dea-number (string-ascii 20)) (name (string-ascii 100)))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (ok (map-set authorized-users user {
            role: role,
            dea-number: dea-number,
            name: name,
            is-active: true,
            authorized-date: block-height
        }))
    )
)

;; Revoke user authorization
(define-public (revoke-access (user principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (match (map-get? authorized-users user)
            user-data (ok (map-set authorized-users user (merge user-data { is-active: false })))
            err-user-not-found
        )
    )
)

;; Record a new prescription
(define-public (record-prescription 
    (patient-id (string-ascii 50))
    (patient-name (string-ascii 100))
    (drug-name (string-ascii 100))
    (drug-schedule uint)
    (quantity uint)
    (prescriber-dea (string-ascii 20))
    (notes (string-ascii 500)))
    (let
        (
            (prescription-id (+ (var-get prescription-nonce) u1))
        )
        (asserts! (is-authorized-user tx-sender) err-not-authorized)
        (asserts! (> quantity u0) err-invalid-quantity)
        (asserts! (<= drug-schedule u5) err-invalid-prescription)
        
        (map-set prescriptions prescription-id {
            patient-id: patient-id,
            patient-name: patient-name,
            drug-name: drug-name,
            drug-schedule: drug-schedule,
            quantity: quantity,
            prescriber: tx-sender,
            prescriber-dea: prescriber-dea,
            date-prescribed: block-height,
            date-dispensed: u0,
            is-dispensed: false,
            notes: notes
        })
        
        (var-set prescription-nonce prescription-id)
        (ok prescription-id)
    )
)

;; Dispense prescription and update inventory
(define-public (dispense-prescription (prescription-id uint))
    (let
        (
            (prescription (unwrap! (map-get? prescriptions prescription-id) err-prescription-not-found))
            (drug-name (get drug-name prescription))
            (quantity (get quantity prescription))
            (current-inventory (unwrap! (map-get? inventory drug-name) err-inventory-not-found))
            (current-stock (get current-stock current-inventory))
        )
        (asserts! (is-authorized-user tx-sender) err-not-authorized)
        (asserts! (not (get is-dispensed prescription)) err-invalid-prescription)
        (asserts! (>= current-stock quantity) err-insufficient-inventory)
        
        ;; Update prescription as dispensed
        (map-set prescriptions prescription-id (merge prescription {
            is-dispensed: true,
            date-dispensed: block-height
        }))
        
        ;; Update inventory
        (map-set inventory drug-name (merge current-inventory {
            current-stock: (- current-stock quantity),
            last-updated: block-height,
            updated-by: tx-sender
        }))
        
        ;; Add DEA log entry
        (unwrap! (add-dea-log-entry "DISPENSED" drug-name quantity (- current-stock quantity) prescription-id "Prescription dispensed") err-invalid-prescription)
        
        (ok true)
    )
)

;; Add DEA log entry
(define-public (add-dea-log-entry 
    (transaction-type (string-ascii 20))
    (drug-name (string-ascii 100))
    (quantity uint)
    (balance-after uint)
    (reference-id uint)
    (notes (string-ascii 300)))
    (let
        (
            (log-id (+ (var-get dea-log-nonce) u1))
        )
        (asserts! (is-authorized-user tx-sender) err-not-authorized)
        
        (map-set dea-logs log-id {
            transaction-type: transaction-type,
            drug-name: drug-name,
            quantity: quantity,
            balance-after: balance-after,
            timestamp: block-height,
            responsible-party: tx-sender,
            reference-id: reference-id,
            notes: notes
        })
        
        (var-set dea-log-nonce log-id)
        (ok log-id)
    )
)

;; Update inventory (receiving shipments)
(define-public (update-inventory 
    (drug-name (string-ascii 100))
    (quantity-received uint)
    (expiration-date uint)
    (lot-number (string-ascii 50)))
    (let
        (
            (current-inventory (default-to 
                { current-stock: u0, reorder-point: u50, last-updated: u0, expiration-date: u0, lot-number: "", updated-by: tx-sender }
                (map-get? inventory drug-name)
            ))
            (new-stock (+ (get current-stock current-inventory) quantity-received))
        )
        (asserts! (is-authorized-user tx-sender) err-not-authorized)
        (asserts! (> quantity-received u0) err-invalid-quantity)
        
        (map-set inventory drug-name {
            current-stock: new-stock,
            reorder-point: (get reorder-point current-inventory),
            last-updated: block-height,
            expiration-date: expiration-date,
            lot-number: lot-number,
            updated-by: tx-sender
        })
        
        ;; Add DEA log entry for receipt
        (unwrap! (add-dea-log-entry "RECEIVED" drug-name quantity-received new-stock u0 "Inventory received") err-invalid-prescription)
        
        (ok new-stock)
    )
)

;; Flag suspicious activity
(define-public (flag-suspicious-activity 
    (activity-type (string-ascii 100))
    (user principal)
    (details (string-ascii 500)))
    (let
        (
            (activity-id (+ (var-get dea-log-nonce) u1))
        )
        (asserts! (is-authorized-user tx-sender) err-not-authorized)
        
        (map-set suspicious-activities activity-id {
            activity-type: activity-type,
            user: user,
            timestamp: block-height,
            details: details,
            reviewed: false
        })
        
        (ok activity-id)
    )
)

;; Read-Only Functions

;; Get prescription details
(define-read-only (get-prescription-details (prescription-id uint))
    (map-get? prescriptions prescription-id)
)

;; Get DEA log entry
(define-read-only (get-dea-log (log-id uint))
    (map-get? dea-logs log-id)
)

;; Get inventory status
(define-read-only (get-inventory-status (drug-name (string-ascii 100)))
    (map-get? inventory drug-name)
)

;; Get user permissions
(define-read-only (get-user-permissions (user principal))
    (map-get? authorized-users user)
)

;; Check if inventory needs reorder
(define-read-only (needs-reorder (drug-name (string-ascii 100)))
    (match (map-get? inventory drug-name)
        inventory-data (ok (<= (get current-stock inventory-data) (get reorder-point inventory-data)))
        err-inventory-not-found
    )
)

;; Get total prescriptions count
(define-read-only (get-prescription-count)
    (ok (var-get prescription-nonce))
)

;; Get total DEA logs count
(define-read-only (get-dea-log-count)
    (ok (var-get dea-log-nonce))
)

;; Verify compliance status
(define-read-only (verify-compliance)
    (ok {
        total-prescriptions: (var-get prescription-nonce),
        total-logs: (var-get dea-log-nonce),
        contract-status: "ACTIVE"
    })
)

