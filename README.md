# SecureRoute: Intelligent Logistics Routing & Automated Driver Dispatch Engine

SecureRoute is an enterprise-grade Salesforce CRM backend solution engineered to automate dispatch workflows, optimize driver assignment, and asynchronously calculate shipping tracking metrics. By leveraging bulkified Apex trigger patterns and decoupled REST integration architectures, the engine orchestrates complex multi-staged data processing safely without blocking frontend user interface execution threads.

---

## 🛠️ System Architecture & Execution Lifecycle

The platform splits transactional execution into distinct execution rings to maximize performance and strictly adhere to Salesforce multi-tenant governor limits:

### 1. Synchronous Allocation Phase (`Before Insert`)
When a new shipment dispatch record (Standard `Case` extended framework) enters the database pipeline, the system captures it before writing data to disk. The engine constructs map matrices indexing active enterprise resources (`User.Department`) matching the package’s destination vector (`Case.Destination_Hub__c`). Record ownership is automatically reassigned in flight, minimizing database lock contention.

### 2. Asynchronous Integration Phase (`After Insert`)
Once a transaction successfully clears database commit checkpoints and receives permanent database identifiers, the record state is handed off to a decoupled background execution ring using Apex `@future(callout=true)` annotations. This prevents network latency bottlenecks on the UI layer.

### 3. Graceful Degradation & Fallback Ring
To guard against internet timeouts or third-party server network vulnerabilities (e.g., HTTP 401 exceptions on external gateways), the service incorporates an explicit defensive exception handling layer. If a secure public API handshake fails, the engine dynamically intercepts the failure and falls back to a localized operational routing layout seamlessly.

---

## 📂 Repository Code Artifacts

The core logic of this architecture is driven by three main metadata files included in this repository:

- **`CaseTrigger.trigger`**: The main execution orchestrator. It segregates execution contexts into explicit `before insert` and `after insert` routing streams, ensuring proper transaction timing.
- **`CaseTriggerHandler.cls`**: Houses the bulkified mapping logic. It dynamically links shipping hubs to corresponding active driver territories and tracks data-loading array loops safely.
- **`LogisticsIntegrationService.cls`**: The programmatic communications engine. It constructs RESTful outbound configurations, injects explicit browser network descriptors, executes JSON untyped object map serialization, and updates the database context.

---

## 🧠 Core Competencies & Interview Takeaways

This project serves as a practical demonstration of advanced Salesforce programmatic development principles:

- **Decoupled Multi-Threaded Architectures**: Proven ability to leverage asynchronous execution rings to isolate third-party API dependencies from blocking synchronous database locks.
- **Defensive Design Engineering**: Demonstrated experience writing self-healing code blocks that gracefully degrade to secondary functional workflows during external endpoint exceptions.
- **Dynamic Data Parsing**: Expertise in using primitive collections (`Set<Id>`, `Map<String, Object>`) and untyped JSON deserialization matrices to extract nested server attributes fluidly without using rigid wrapper models.
- **Platform Infrastructure Security**: Complete configuration experience setting up modern Permission Sets, managing External Credential Principals, and whitelisting trusted remote network paths.
