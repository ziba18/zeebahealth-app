import pytest
from app.routers.legal import privacy_policy, terms_of_service


@pytest.mark.xfail(
    strict=True,
    reason="The owner's postal address and ICO number are still to be filled in: do not publish these pages before that.",
)
@pytest.mark.parametrize("page", [privacy_policy, terms_of_service])
def test_pages_render_without_unfilled_placeholders(page):
    html = page().body.decode()
    assert "Zeeba Health" in html
    assert "[" not in html.split("<body", 1)[1], "unfilled [placeholder] left in a public page"


def test_terms_do_not_exclude_liability_for_personal_injury():
    html = terms_of_service().body.decode()
    assert "death or personal injury" in html
