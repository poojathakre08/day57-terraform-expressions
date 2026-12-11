# DevOps Winter Arc — Day 57: Mastering Terraform Functions & Expressions

## 🏗️ Architecture Diagram

![Architecture Diagram](./screenshots/architecture-diagram.png)

---

## 🎯 Lab Purpose & Key Takeaways

This zero-cost, local-only Terraform exercise (utilizing `hashicorp/local ~> 2.5`) explores how to design dynamic, maintainable, and DRY (Don't Repeat Yourself) Infrastructure-as-Code templates without provisioning cloud infrastructure. Core skills practiced include:

- **Built-in Functions:** Transforming strings and querying collections with `length()`, `upper()`, `lower()`, `join()`, and `lookup()`
- **Conditional Logic:** Assigning resource configurations dynamically via ternary expressions (`condition ? true_val : false_val`)
- **Collection Iteration:** Reshaping and filtering lists and maps with `for` expressions
- **Resource Scaling Meta-Arguments:** Contrasting lifecycle behavior between `for_each` and `count`
- **Dynamic Blocks:** Programmatically generating repeated nested blocks from collections (reference example)
- **Live Expression Testing:** Validating syntax and outputs interactively inside `terraform console`

---

## 📂 Directory Structure

```text
day57-terraform-expressions/
├── main.tf                  # Provider setup, environment map variable, and for_each local_file resource, Locals & outputs demonstrating functions, conditionals, for expressions, and lookup()           # Locals and outputs demonstrating functions, conditionals, and for expressions
├── dynamic-reference.tf     # Reference-only example of dynamic nested blocks (not executed)
├── screenshots/
└── README.md
```

---

## 🚀 Step-by-Step Lab Guide

### 1. Initialize, Format, and Validate Configuration

```bash
terraform init
terraform fmt -recursive
terraform validate
```

### 2. Review Execution Plan & Apply

```bash
terraform plan
terraform apply -auto-approve
```

### 3. Verify Generated Environment Files

```bash
cat dev.txt test.txt prod.txt
```

**Expected file outputs:**
- `dev.txt` → `DEV: Development environment`
- `test.txt` → `TEST: Testing environment`
- `prod.txt` → `PROD: Production environment`

### 4. Interactive Testing via `terraform console`

```hcl
> length(["dev", "test", "prod"])
3

> upper("winter arc")
"WINTER ARC"

> join(", ", ["dev", "test", "prod"])
"dev, test, prod"

> [for name in ["dev", "test", "prod"] : upper(name)]
[
  "DEV",
  "TEST",
  "PROD",
]

> lookup({ dev = "small", prod = "large" }, "test", "medium")
"medium"
```

### 5. Lifecycle & State Drift Verification (Add, Update, Remove)

Modifying `var.environments`—by removing `test`, editing `dev`, keeping `prod` intact, and adding `staging`—yields the following Terraform plan actions on re-apply:

- `test.txt`: Destroyed (`-`)
- `dev.txt`: Updated in-place (`~`)
- `prod.txt`: Unchanged
- `staging.txt`: Created (`+`)

### 6. Clean Up Environment

```bash
terraform destroy -auto-approve
```

---

## 🔄 Feature Matrix: `count` vs `for_each` vs `dynamic` Block

| Criteria | `count` (Resource-Level) | `for_each` (Resource-Level) | `dynamic` Block (Nested-Block Level) |
| :--- | :--- | :--- | :--- |
| **Granularity** | Multiplies top-level resource instances | Multiplies top-level resource instances | Generates repeated nested sub-blocks inside a single resource |
| **Reference Syntax** | Zero-based integer index (`count.index`) | Map key or set element (`each.key`, `each.value`) | Custom or block-label iterator (`<label>.key`, `<label>.value`) |
| **Deletion Behavior** | Removing middle elements shifts indices and forces resource recreation | Cleanly destroys only the removed key without disturbing siblings | Reconciles nested blocks in-place within the parent resource |
| **Ideal Scenario** | Identical resources or boolean feature flags (`count = var.enabled ? 1 : 0`) | Distinct resources mapped to unique identifiers (`dev`, `test`, `prod`) | Repeated nested configuration blocks (e.g., Security Group `ingress` rules) |

---

## 🎤 Terraform Interview Study Notes

1. **What defines a Terraform expression?**
   - Any syntax construct that evaluates to a value—such as literals, variable or attribute references, built-in function calls, arithmetic/comparison operators, conditionals, and `for` loops—used to compute arguments dynamically.

2. **List five commonly used built-in Terraform functions.**
   - `length()`, `upper()`, `join()`, `lookup()`, and `file()` (along with `lower()`, `split()`, `replace()`, `format()`, `try()`, and `coalesce()`).

3. **How do conditional expressions operate in HCL?**
   - They follow standard ternary syntax (`condition ? true_val : false_val`), evaluating a boolean expression and returning `true_val` if true or `false_val` if false.

4. **What problem do `for` expressions solve?**
   - They iterate over collections (list, tuple, set, or map) to transform and optionally filter items into a new tuple (`[...]`) or map/object (`{...}`).

5. **Why prefer `for_each` over `count` for named environments?**
   - `count` tracks resources by sequential integer indices (`0`, `1`, `2...`), meaning deleting an item from the middle shifts subsequent indices and triggers destructive recreations. `for_each` binds each resource to a unique map key or set value, allowing safe additions and removals in isolation.

6. **What is the purpose of a `dynamic` block?**
   - It iterates over a collection via `for_each` and a nested `content` block to dynamically construct repeatable sub-blocks inside a resource or data source.

7. **How does a `dynamic` block contrast with resource-level `for_each`?**
   - Resource-level `for_each` creates separate, standalone resource instances in Terraform state, whereas a `dynamic` block generates multiple nested blocks inside one parent resource.

8. **When would you use `terraform console`?**
   - Use it as an interactive REPL shell to test functions, debug complex expressions, and inspect state or variable values without modifying real infrastructure.