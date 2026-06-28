# Project-Specific Agent Rules

## Japanese Localization Guidelines

1. **Verify Complete Translation Coverage**:
   - When updating or refactoring SwiftUI code and localized resources (like `.xcstrings`), ensure that all new strings or modified keys are fully populated in both English and Japanese.
   - Do not leave placeholder English strings in the Japanese translation sections of the catalog.

2. **Ensure Natural Japanese Phrasing**:
   - Avoid literal or robotic direct translations of English medical or legal disclaimers. 
   - Keep the tone polite, professional, and clear.
   - For de-medicalization changes, translate "therapy/treatment" to natural, user-friendly equivalents like "睡眠コンディショニング" (sleep conditioning) or "プログラム" (program), and "clinical screening" to "自己チェック" (self-check) or "確認" (check).
   - Refer to the global `natural-japanese` skill instructions to remove template-like phrasing, excessive politeness, hedge words, abstract buzzwords, and symbol overuse.
