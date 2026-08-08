
%{
#include <stdio.h>
#include <string.h>
#include <ctype.h>

/* ---- global counters used for the final summary report ---- */
static int emails            = 0;
static int urls              = 0;
static int phones            = 0;
static int floats            = 0;
static int integers          = 0;
static int identifiers       = 0;
static int html_tags         = 0;
static int comments_removed  = 0;
static int redundant_words   = 0;
static int passwords_checked = 0;

static long special_chars = 0;
static long spaces        = 0;
static long tabs          = 0;
static long newlines      = 0;

/* ---- state used by the Word Redundancy Detector (task 8) ---- */
static char last_word[256] = "";
static int  have_last      = 0;

/* ---- helper for the Password Strength Checker (task 6) ---- */
static void check_password(const char *raw);
%}

%option noyywrap noinput nounput

%%

    /* ---------- 2. Comment remover: strip line comments and block comments ---------- */
"//".*                                      { comments_removed++; }
"/*"([^*]|"*"+[^*/])*"*"+"/"                { comments_removed++; }

    /* ---------- 6. Password strength checker: "quoted tokens" ---------- */
\"[^"\n]*\"                                 { passwords_checked++; check_password(yytext); }

    /* ---------- 1. Email extractor ---------- */
[A-Za-z0-9._%+-]+"@"[A-Za-z0-9.-]+"."[A-Za-z]{2,} {
                                                emails++;
                                                printf("[EMAIL]      %s\n", yytext);
                                             }

    /* ---------- 5. URL extractor ---------- */
(https?:\/\/|www\.)[^ \t\n\r"'<>]+          {
                                                urls++;
                                                printf("[URL]        %s\n", yytext);
                                             }

    /* ---------- 9. International phone number recognizer ---------- */
\+[0-9]{7,15}                               {
                                                phones++;
                                                printf("[PHONE]      %s  (%d digits after '+')\n",
                                                       yytext, (int)strlen(yytext) - 1);
                                             }

    /* ---------- 7. HTML tag recognizer ---------- */
"<"\/?[A-Za-z][A-Za-z0-9]*([ \t]+[^<>]*)?\/?">"  {
                                                html_tags++;
                                                printf("[HTML-TAG]   %s\n", yytext);
                                             }

    /* ---------- 3. Float vs Integer ---------- */
[0-9]+"."[0-9]+                             {
                                                floats++;
                                                printf("[FLOAT]      %s\n", yytext);
                                             }
[0-9]+                                      {
                                                integers++;
                                                printf("[INTEGER]    %s\n", yytext);
                                             }

    /* ---------- 4. Identifier validator + 8. Redundancy detector ---------- */
[A-Za-z_][A-Za-z0-9_]*                      {
                                                identifiers++;
                                                if (have_last && strcasecmp(last_word, yytext) == 0) {
                                                    redundant_words++;
                                                    printf("[IDENTIFIER] %-15s <-- ** repeated word warning: '%s %s' **\n",
                                                           yytext, last_word, yytext);
                                                } else {
                                                    printf("[IDENTIFIER] %s\n", yytext);
                                                }
                                                strncpy(last_word, yytext, sizeof(last_word) - 1);
                                                last_word[sizeof(last_word) - 1] = '\0';
                                                have_last = 1;
                                             }

    /* ---------- 10. Whitespace / tab counting ---------- */
    /* (whitespace does NOT clear have_last, so "the  the" across spaces/
       newlines is still caught by the redundancy detector) */
[ \t]+                                      {
                                                for (char *p = yytext; *p; p++) {
                                                    if (*p == '\t') tabs++; else spaces++;
                                                }
                                             }
\n                                           { newlines++; }

    /* ---------- 10. Special character counter ---------- */
[!@#$%\^&*~`|\\_/:;,.=+\-]                  { special_chars++; have_last = 0; }

    /* ---------- anything else (brackets, quotes leftover, etc.) ---------- */
.                                            { have_last = 0; }

%%

/* =====================================================================
 * check_password(): implements task 6 on the text found inside quotes.
 * Rules: strong  = length>=8 AND has upper+lower+digit+special
 *        medium  = length>=6 AND satisfies 3 of the 4 categories
 *        weak    = anything else
 * ===================================================================== */
static void check_password(const char *raw) {
    int len = (int)strlen(raw) - 2;           /* strip the two surrounding quotes */
    if (len < 0) len = 0;

    int has_upper = 0, has_lower = 0, has_digit = 0, has_special = 0;
    for (int i = 1; raw[i] != '\0' && raw[i + 1] != '\0'; i++) {
        unsigned char c = (unsigned char)raw[i];
        if (isupper(c))       has_upper = 1;
        else if (islower(c))  has_lower = 1;
        else if (isdigit(c))  has_digit = 1;
        else if (!isspace(c)) has_special = 1;
    }

    int score = has_upper + has_lower + has_digit + has_special;
    const char *verdict;
    if (len >= 8 && score == 4)      verdict = "STRONG";
    else if (len >= 6 && score >= 3) verdict = "MEDIUM";
    else                              verdict = "WEAK";

    printf("[PASSWORD]   %s  -> length=%d upper=%d lower=%d digit=%d special=%d => %s\n",
           raw, len, has_upper, has_lower, has_digit, has_special, verdict);
}

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) { perror("fopen"); return 1; }
    }

    printf("==========================================================\n");
    printf(" The Universal Lexical Analyzer - Token Stream\n");
    printf("==========================================================\n\n");

    yylex();

    printf("\n==========================================================\n");
    printf(" Summary Report\n");
    printf("==========================================================\n");
    printf("Emails found              : %d\n", emails);
    printf("URLs found                : %d\n", urls);
    printf("Phone numbers found       : %d\n", phones);
    printf("HTML tags found           : %d\n", html_tags);
    printf("Floats found              : %d\n", floats);
    printf("Integers found            : %d\n", integers);
    printf("Identifiers found         : %d\n", identifiers);
    printf("Redundant word warnings   : %d\n", redundant_words);
    printf("Passwords checked         : %d\n", passwords_checked);
    printf("Comments removed          : %d\n", comments_removed);
    printf("Special characters        : %ld\n", special_chars);
    printf("Spaces                    : %ld\n", spaces);
    printf("Tabs                      : %ld\n", tabs);
    printf("Newlines                  : %ld\n", newlines);

    if (argc > 1) fclose(yyin);
    return 0;
}
