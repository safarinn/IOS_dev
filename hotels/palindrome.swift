let text = "abba"

func isPalindrome(_ text: String) -> Bool {
    for i in 0..<text.count / 2 {
        let startIndex = text
        let endIndex = text.index(text.endIndex, offsetBy: -(i + 1))
        if text[startIndex] != text[endIndex] {
            return false
        }
    }
    return true
}

print(isPalindrome(text))