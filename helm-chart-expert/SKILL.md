---
name: helm-chart-expert
description: Design, organize, and manage Helm charts for templating and packaging Kubernetes applications with reusable configurations. Use when creating Helm charts, packaging Kubernetes applications, or implementing templated deployments.
---

# Helm Chart Expert

Comprehensive guidance for creating, organizing, and managing Helm charts for packaging and deploying Kubernetes applications.

## Purpose

This skill provides step-by-step instructions for building production-ready Helm charts, including chart structure, templating patterns, values management, and validation strategies.

## When to Use This Skill

Use this skill when you need to:

- Create new Helm charts from scratch
- Package Kubernetes applications for distribution
- Manage multi-environment deployments with Helm
- Implement templating for reusable Kubernetes manifests
- Set up Helm chart repositories
- Follow Helm best practices and conventions

## Routing

- **Chart Design Guide**: make sure to always check `references/design-guide.md` for helm chart design and guidelines.
- **Create or modify a chart:** Read `references/details.md` before changing files. Follow its workflow through validation, then run `scripts/validate-chart.sh <chart-directory>`.
- **Review chart layout, `Chart.yaml`, values, templates, dependencies, or packaging:** Read the matching section of `references/chart-structure.md`.
- **Need a worked pattern or command sequence:** Read the matching section of `references/details.md`.
- **Need material from `references/docs/`:** Run `scripts/search-docs.sh "<query>" [docs-subdirectory]` before reading documentation. Use it for Helm behavior, best practices, commands, troubleshooting, APIs, or version-sensitive guidance; then read only matching files. Use section indexes for broader topics and never load the whole documentation tree.

For chart changes, stop only after the chart renders and lints successfully and the validation script completes without errors. Report warnings separately from failures.

## Best Practices

1. **Use semantic versioning** for chart and app versions
2. **Document all values** in values.yaml with comments
3. **Use template helpers** for repeated logic
4. **Validate charts** before packaging
5. **Pin dependency versions** explicitly
6. **Use conditions** for optional resources
7. **Follow naming conventions** (lowercase, hyphens)
8. **Include NOTES.txt** with usage instructions
9. **Add labels** consistently using helpers
10. **Test installations** in all environments

## Troubleshooting

**Template rendering errors:**

```bash
helm template my-app ./my-app --debug
```

**Dependency issues:**

```bash
helm dependency update
helm dependency list
```

**Installation failures:**

```bash
helm install my-app ./my-app --dry-run --debug
kubectl get events --sort-by='.lastTimestamp'
```
