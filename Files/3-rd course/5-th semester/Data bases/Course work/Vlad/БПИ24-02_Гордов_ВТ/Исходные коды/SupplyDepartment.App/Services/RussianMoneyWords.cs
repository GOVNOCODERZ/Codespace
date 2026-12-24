using System.Text;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Преобразование денежной суммы в рублях в строку прописью (на русском языке).
/// </summary>
public static class RussianMoneyWords
{
    private static readonly string[] Hundreds =
        ["", "сто", "двести", "триста", "четыреста", "пятьсот", "шестьсот", "семьсот", "восемьсот", "девятьсот"];

    private static readonly string[] Tens =
        ["", "", "двадцать", "тридцать", "сорок", "пятьдесят", "шестьдесят", "семьдесят", "восемьдесят", "девяносто"];

    private static readonly string[] Teens =
        ["десять", "одиннадцать", "двенадцать", "тринадцать", "четырнадцать", "пятнадцать", "шестнадцать", "семнадцать", "восемнадцать", "девятнадцать"];

    private static readonly string[] UnitsMale =
        ["", "один", "два", "три", "четыре", "пять", "шесть", "семь", "восемь", "девять"];

    private static readonly string[] UnitsFemale =
        ["", "одна", "две", "три", "четыре", "пять", "шесть", "семь", "восемь", "девять"];

    /// <summary>
    /// Возвращает сумму прописью в формате «Двенадцать тысяч триста сорок пять рублей 67 копеек».
    /// </summary>
    public static string ToWords(decimal amount)
    {
        if (amount < 0m)
        {
            throw new ArgumentOutOfRangeException(nameof(amount), amount, "Сумма прописью не может быть отрицательной.");
        }

        var rounded = Math.Round(amount, 2, MidpointRounding.AwayFromZero);
        var rubles = (long)decimal.Truncate(rounded);
        var kopecks = (int)((rounded - rubles) * 100m);

        var sb = new StringBuilder();

        if (rubles == 0)
        {
            sb.Append("ноль");
        }
        else
        {
            AppendGroup(sb, (int)(rubles / 1_000_000_000L), female: false, "миллиард", "миллиарда", "миллиардов");
            rubles %= 1_000_000_000L;

            AppendGroup(sb, (int)(rubles / 1_000_000L), female: false, "миллион", "миллиона", "миллионов");
            rubles %= 1_000_000L;

            AppendGroup(sb, (int)(rubles / 1_000L), female: true, "тысяча", "тысячи", "тысяч");
            rubles %= 1_000L;

            AppendTriad(sb, (int)rubles, female: false);
        }

        var rubleWord = ChooseForm((long)decimal.Truncate(rounded), "рубль", "рубля", "рублей");
        var kopeckWord = ChooseForm(kopecks, "копейка", "копейки", "копеек");

        var text = sb.ToString().Trim();
        var capitalized = char.ToUpperInvariant(text[0]) + text[1..];
        return $"{capitalized} {rubleWord} {kopecks:00} {kopeckWord}";
    }

    private static void AppendGroup(StringBuilder sb, int value, bool female, string form1, string form2, string form5)
    {
        if (value <= 0)
        {
            return;
        }

        AppendTriad(sb, value, female);
        AppendWord(sb, ChooseForm(value, form1, form2, form5));
    }

    private static void AppendTriad(StringBuilder sb, int value, bool female)
    {
        if (value <= 0)
        {
            return;
        }

        var h = value / 100;
        var rest = value % 100;

        if (h > 0)
        {
            AppendWord(sb, Hundreds[h]);
        }

        if (rest >= 10 && rest <= 19)
        {
            AppendWord(sb, Teens[rest - 10]);
        }
        else
        {
            var t = rest / 10;
            var u = rest % 10;
            if (t > 0)
            {
                AppendWord(sb, Tens[t]);
            }

            if (u > 0)
            {
                AppendWord(sb, female ? UnitsFemale[u] : UnitsMale[u]);
            }
        }
    }

    private static void AppendWord(StringBuilder sb, string word)
    {
        if (sb.Length > 0)
        {
            sb.Append(' ');
        }

        sb.Append(word);
    }

    private static string ChooseForm(long number, string form1, string form2, string form5)
    {
        var n = Math.Abs(number) % 100;
        if (n >= 11 && n <= 19)
        {
            return form5;
        }

        return (n % 10) switch
        {
            1 => form1,
            2 or 3 or 4 => form2,
            _ => form5
        };
    }
}
