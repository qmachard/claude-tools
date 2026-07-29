# Step 07 — Non-Functional Requirements

Define quality attributes with measurable criteria.

## Rules
- Every NFR MUST be measurable with specific metrics
- Template: "The system shall [metric] [condition] [measurement method]"
- Cover: performance, security, scalability, reliability, accessibility

## NFR Quality Standards

**Good**:
- ✅ "API response < 200ms for 95th percentile measured by APM"
- ✅ "99.9% uptime during business hours measured by provider SLA"
- ✅ "Support 10,000 concurrent users measured by load testing"

**Bad**:
- ❌ "The system shall be scalable" (unmeasurable)
- ❌ "High availability required" (vague)
- ❌ "Response time under 1 second" (missing context)

## Process

1. **Define NFR categories** based on project:

   ### Performance
   - Response times (with percentiles and conditions)
   - Throughput targets
   - Resource utilization limits

   ### Security
   - Authentication requirements
   - Data encryption standards
   - Compliance requirements (from domain step)

   ### Scalability
   - Concurrent user targets
   - Data volume growth expectations
   - Horizontal/vertical scaling needs

   ### Reliability
   - Uptime targets (with measurement method)
   - Recovery time objectives (RTO)
   - Recovery point objectives (RPO)

   ### Accessibility
   - WCAG compliance level
   - Browser/device support matrix
   - Internationalization requirements

2. **Draft NFRs**:
   ```markdown
   ## Non-Functional Requirements

   ### Performance
   - NFR1: {measurable requirement}

   ### Security
   - NFR2: {measurable requirement}

   ### Scalability
   - NFR3: {measurable requirement}

   ### Reliability
   - NFR4: {measurable requirement}

   ### Accessibility
   - NFR5: {measurable requirement}
   ```

3. **Validate with `team-architect`** (unless `{economy_mode}`):
   - Are targets realistic?
   - Any missing categories for this domain?
   - Conflict with any FRs?

4. **Present** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📊 Non-Functional Requirements

   {N} NFRs across {N} categories
   All measurable: ✓

   [C] Continue — [A] Adjust
   ```

5. **Append to document**, update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load and execute `step-08-polish.md`. Do not stop between this step and the next step.

## Next
Load `step-08-polish.md`
