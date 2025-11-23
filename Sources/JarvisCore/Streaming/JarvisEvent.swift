import Foundation

public enum JarvisEvent {
    case modelThinking(String)                 // части ответа модели
    case agentStepPlanned(Int, String)         // номер шага, описание
    case agentStepStarted(Int, String)
    case agentStepFinished(Int, String, Bool)  // step, output, success
    case finalAnswer(String)
    case error(String)
}


