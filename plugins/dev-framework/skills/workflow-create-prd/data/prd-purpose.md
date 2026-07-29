# PRD Purpose & Quality Standards

## What is a PRD?

A dual-audience document serving:
1. **Human stakeholders** — Vision, strategy, communication
2. **Downstream AI agents** — UX Design → Architecture → Epics → Development

## Core Principles

### Information Density
Every sentence must carry information weight. Zero fluff.

**Anti-patterns**:
- ❌ "The system will allow users to..." → ✅ "Users can..."
- ❌ "It is important to note that..." → ✅ State directly
- ❌ "In order to..." → ✅ "To..."

### Traceability Chain
```
Vision → Success Criteria → User Journeys → Functional Requirements
```
Every FR traces back to a documented user need.

### FR Quality (SMART)
- **Specific**: Clear capability
- **Measurable**: Testable criteria
- **Attainable**: Realistic
- **Relevant**: Aligns with business objectives
- **Traceable**: Links to source

**Good**: "Users can reset password via email link"
**Bad**: "System sends JWT via email and validates with database" (implementation)

### NFR Quality
Template: "The system shall [metric] [condition] [measurement method]"

**Good**: "API response < 200ms for 95th percentile measured by APM"
**Bad**: "The system shall be scalable" (unmeasurable)

## Required Sections
1. Executive Summary (vision, differentiator, users)
2. Success Criteria (SMART metrics)
3. Product Scope (MVP/Growth/Vision)
4. User Journeys (all user types)
5. Domain Requirements (if regulated industry)
6. Functional Requirements (capability contract)
7. Non-Functional Requirements (quality attributes)

## Downstream Impact
- **UX**: Journeys → flows, FRs → design requirements
- **Architecture**: FRs → capabilities, NFRs → decisions
- **Epics/Stories**: FRs → stories, AC → tests
- **Dev Agents**: Precise requirements → implementation clarity
