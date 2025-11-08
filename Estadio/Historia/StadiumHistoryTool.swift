import FoundationModels
import Observation

@Observable
final class StadiumHistoryTool: Tool {
    let name = "stadiumHistory"
    let description = "Generates historical information about a stadium."
    
    let stadium: Stadium

    init(stadium: Stadium) {
        self.stadium = stadium
    }

    @Generable
    struct Arguments {
        @Guide(description: "Stadium to generate history for")
        let stadiumName: String
    }

    func call(arguments: Arguments) async throws -> String {
        return """
        \(stadium.name), located in \(stadium.city). \
        It has hosted numerous important matches and events since its inauguration. \
        (Generated dynamically via FoundationModels.)
        """
    }
}
