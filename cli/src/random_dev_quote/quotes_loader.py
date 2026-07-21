import json
import os
from importlib import resources

def load_quotes():
    """
    Loads quotes from the bundled quotes.json data file.
    Includes fallbacks for different Python versions.
    """
    try:
        # Modern Python 3.9+ resources loading
        try:
            import importlib.resources as pkg_resources
            ref = pkg_resources.files('random_dev_quote.data') / 'quotes.json'
            with ref.open('r', encoding='utf-8') as f:
                return json.load(f)
        except AttributeError:
            # Fallback for older python versions
            with resources.open_text('random_dev_quote.data', 'quotes.json') as f:
                return json.load(f)
    except Exception:
        # File path fallback if run as script/module directly
        base_dir = os.path.dirname(os.path.abspath(__file__))
        path = os.path.join(base_dir, 'data', 'quotes.json')
        if os.path.exists(path):
            with open(path, 'r', encoding='utf-8') as f:
                return json.load(f)
        raise FileNotFoundError("Could not find quotes.json in package resources.")

def get_random_quote(quotes, category=None):
    """
    Returns a random quote. Can be optionally filtered by category.
    """
    import random
    filtered = quotes
    if category:
        filtered = [q for q in quotes if q['category'].lower() == category.lower()]
    if not filtered:
        return None
    return random.choice(filtered)

def get_quote_by_id(quotes, quote_id):
    """
    Returns a quote matching a specific ID (1-365).
    """
    for q in quotes:
        if q['id'] == quote_id:
            return q
    return None

def get_categories(quotes):
    """
    Returns a list of all unique categories in the database.
    """
    return sorted(list(set(q['category'] for q in quotes)))
