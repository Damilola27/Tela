import Foundation

/// Every error the user can see. Each case has one clear message,
/// so screens never show raw system errors.
enum OrderError: Error, Equatable {
    case emptyName
    case emptyStyle
    case invalidPrice
    case pastDeliveryDate
    case loadFailed
    case saveFailed

    var userMessage: String {
        switch self {
        case .emptyName:
            return "Please enter the customer's first name."
        case .emptyStyle:
            return "Please enter the style, for example Agbada or Kaftan."
        case .invalidPrice:
            return "Please enter a price in naira greater than 0."
        case .pastDeliveryDate:
            return "The delivery date cannot be in the past."
        case .loadFailed:
            return "Your saved orders could not be opened. Please restart the app."
        case .saveFailed:
            return "The order could not be saved. Please try again."
        }
    }
}
