import unittest
from unittest.mock import patch

import app


class FakeModel:
    def __init__(self, content: str) -> None:
        self.content = content
        self.completion_options: dict[str, object] | None = None

    def tokenize(self, text: bytes, add_bos: bool = True) -> list[int]:
        return ([0] if add_bos else []) + list(text)

    def detokenize(self, tokens: list[int]) -> bytes:
        return bytes(tokens)

    def create_chat_completion(self, **options: object) -> dict[str, object]:
        self.completion_options = options
        return {
            "choices": [{"message": {"content": self.content}}]
        }


class SuggestionTests(unittest.TestCase):
    def test_demo_returns_draft_and_retrieved_sources(self):
        result = app.make_suggestion(
            "Como guardo uma credencial no cofre?", "demo"
        )

        self.assertEqual(result["status"], "draft")
        self.assertIn("não foi gerada por um modelo", result["label"])
        self.assertEqual(result["sources"][0]["id"], "KB-DEMO-001")
        self.assertTrue(result["draft"])

    def test_no_knowledge_match_escalates_without_draft(self):
        result = app.make_suggestion(
            "Qual é a previsão do tempo para amanhã?", "demo"
        )

        self.assertEqual(result["status"], "no_suggestion")
        self.assertNotIn("draft", result)

    def test_empty_query_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "Informe a dúvida"):
            app.make_suggestion("   ", "demo")

    def test_unknown_mode_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "Modo de geração"):
            app.make_suggestion("Como guardar credencial?", "unknown")

    def test_llama_cpp_mode_returns_a_reviewable_draft(self):
        model = FakeModel("Rascunho para revisão.")
        with patch("app.get_model", return_value=model):
            result = app.make_suggestion(
                "Como guardo uma credencial no cofre?", "llama_cpp"
            )

        self.assertEqual(result["status"], "draft")
        self.assertIn("requer revisão humana", result["label"])
        self.assertEqual(result["draft"], "Rascunho para revisão.")
        options = model.completion_options
        assert options is not None
        self.assertEqual(
            options["max_tokens"],
            app.MODEL_MAX_OUTPUT_TOKENS,
        )

    def test_llama_cpp_sentinel_escalates_without_a_draft(self):
        model = FakeModel("NO_SUGGESTION")
        with patch("app.get_model", return_value=model):
            result = app.make_suggestion(
                "Como guardo uma credencial no cofre?", "llama_cpp"
            )

        self.assertEqual(result["status"], "no_suggestion")
        self.assertNotIn("draft", result)

    def test_prompt_budget_reserves_space_for_completion(self):
        model = FakeModel("")
        context = app.retrieve_context("Como guardo uma credencial no cofre?")
        messages = app.build_messages(
            model,
            "Como guardo uma credencial no cofre?",
            context,
        )
        prompt_tokens = 0
        for message in messages:
            content = message.get("content")
            self.assertIsInstance(content, str)
            if isinstance(content, str):
                prompt_tokens += len(model.tokenize(content.encode("utf-8")))

        self.assertLessEqual(
            prompt_tokens + app.MODEL_MAX_OUTPUT_TOKENS,
            app.MODEL_CONTEXT_SIZE - app.CHAT_TEMPLATE_TOKEN_RESERVE,
        )


if __name__ == "__main__":
    unittest.main()
