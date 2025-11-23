import Foundation

public struct AgentPlanParser {

    public init() {}

    public func extractPlan(from llmText: String) -> AgentPlan? {
        guard
            let start = llmText.range(of: "<PLAN>"),
            let end = llmText.range(of: "</PLAN>")
        else {
            return nil
        }

        let jsonText = String(llmText[start.upperBound ..< end.lowerBound])

        guard let data = jsonText.data(using: .utf8) else { return nil }

        do {
            let steps = try JSONDecoder().decode([StepItem].self, from: data)
            return AgentPlan(steps: steps)
        } catch {
            return nil
        }
    }
}


