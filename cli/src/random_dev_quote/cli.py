import sys
import argparse
import json
from colorama import init, Fore, Style

from .quotes_loader import load_quotes, get_random_quote, get_quote_by_id, get_categories
from . import __version__

def print_styled_quote(quote_data, day_num=None):
    """
    Prints a beautiful, styled quote inside a text box.
    """
    quote_text = quote_data['quote']
    author = quote_data['author']
    category = quote_data['category']
    qid = quote_data['id']
    
    # Calculate box width
    max_len = 60
    words = quote_text.split(' ')
    lines = []
    current_line = ""
    
    for word in words:
        if len(current_line) + len(word) + 1 <= max_len:
            current_line += (word + " ")
        else:
            lines.append(current_line.strip())
            current_line = word + " "
    if current_line:
        lines.append(current_line.strip())
        
    width = max(max(len(l) for l in lines), 35) + 4
    
    # Border colors
    border_color = Fore.CYAN + Style.BRIGHT
    text_color = Fore.WHITE + Style.BRIGHT
    author_color = Fore.YELLOW
    meta_color = Fore.LIGHTBLACK_EX
    
    print(border_color + "┌" + "─" * (width - 2) + "┐")
    
    # Title / Day header
    header_text = f" DEV QUOTE #{qid} "
    if day_num:
        header_text = f" DEV QUOTE OF THE DAY (Day {day_num}/365) "
    
    padding = (width - len(header_text) - 2) // 2
    header_line = " " * padding + header_text + " " * (width - len(header_text) - 2 - padding)
    print(border_color + "│" + Fore.GREEN + Style.BRIGHT + header_line + border_color + "│")
    print(border_color + "├" + "─" * (width - 2) + "┤")
    
    # Print Quote lines
    for line in lines:
        pad = width - len(line) - 4
        print(border_color + "│  " + text_color + line + " " * pad + border_color + "  │")
        
    print(border_color + "│" + " " * (width - 2) + "│")
    
    # Print Author line
    author_line = f"— {author}"
    author_pad = width - len(author_line) - 4
    print(border_color + "│" + " " * author_pad + author_color + author_line + border_color + "  │")
    
    # Print Category line
    category_line = f"Category: {category}"
    cat_pad = width - len(category_line) - 4
    print(border_color + "│  " + meta_color + category_line + " " * cat_pad + border_color + "  │")
    
    print(border_color + "└" + "─" * (width - 2) + "┘" + Style.RESET_ALL)

def main():
    # Configure stdout to use UTF-8 on Windows/other systems to handle Unicode borders
    if sys.platform.startswith('win'):
        try:
            sys.stdout.reconfigure(encoding='utf-8')
        except AttributeError:
            pass
            
    # Initialize colorama for cross-platform color support
    init()
    
    parser = argparse.ArgumentParser(
        description="Random Dev Quote CLI - An inspiring quotes generator for programmers."
    )
    parser.add_argument(
        "-v", "--version", action="version", version=f"random-dev-quote v{__version__}"
    )
    parser.add_argument(
        "-c", "--category", help="Filter quotes by category (e.g. Debugging, Clean Code, Architecture)"
    )
    parser.add_argument(
        "-d", "--day", type=int, help="Get the specific quote for a day of the year (1-365)"
    )
    parser.add_argument(
        "--categories", action="store_true", help="List all unique quote categories available"
    )
    parser.add_argument(
        "--json", action="store_true", help="Print output in JSON format"
    )
    
    args = parser.parse_args()
    
    try:
        quotes = load_quotes()
    except Exception as e:
        print(f"{Fore.RED}Error loading quotes database: {e}{Style.RESET_ALL}", file=sys.stderr)
        sys.exit(1)
        
    if args.categories:
        categories = get_categories(quotes)
        if args.json:
            print(json.dumps(categories))
        else:
            print(f"{Fore.GREEN}Available Quote Categories:{Style.RESET_ALL}")
            for cat in categories:
                print(f"  - {cat}")
        sys.exit(0)
        
    if args.day:
        if args.day < 1 or args.day > 365:
            print(f"{Fore.RED}Error: Day number must be between 1 and 365.{Style.RESET_ALL}", file=sys.stderr)
            sys.exit(1)
        quote = get_quote_by_id(quotes, args.day)
    else:
        quote = get_random_quote(quotes, category=args.category)
        
    if not quote:
        if args.category:
            print(f"{Fore.RED}No quotes found for category '{args.category}'.{Style.RESET_ALL}", file=sys.stderr)
        else:
            print(f"{Fore.RED}No quote found.{Style.RESET_ALL}", file=sys.stderr)
        sys.exit(1)
        
    if args.json:
        print(json.dumps(quote, indent=2))
    else:
        print_styled_quote(quote, day_num=args.day)

if __name__ == "__main__":
    main()
