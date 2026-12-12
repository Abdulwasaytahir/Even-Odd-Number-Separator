# Even/Odd Number Separator

A menu-driven console program written in x86 assembly language (MASM) with the Irvine32 library. It takes a list of integers, separates them into even and odd numbers, shows statistics for each group, and can read its input from a file and save its results to a file.

Built as the semester project for Computer Organization and Assembly Language (COAL), 3rd semester.

## Features

- Enter up to 50 signed integers from the keyboard
- Load numbers from a text file (`numbers.txt`)
- Display the original list
- Display the separated even and odd lists
- Show the count, sum, largest and smallest value of each group
- Save the complete result to a text file (`results.txt`)
- Input validation for the menu choice, the quantity of numbers, and missing files

## Project requirements covered

| Requirement | How it is met |
| --- | --- |
| User-defined functions | 15 procedures besides `main`, each doing one job |
| Arrays using loops | Three arrays (`numbers`, `evenArr`, `oddArr`) filled, separated, searched and printed with loops |
| File handling | Reads `numbers.txt`, writes `results.txt` |

## Menu

```
==============================================
         EVEN / ODD NUMBER SEPARATOR
==============================================
  1. Enter numbers from keyboard
  2. Load numbers from file (numbers.txt)
  3. Display all numbers
  4. Display separated Even and Odd numbers
  5. Show statistics
  6. Save results to file (results.txt)
  7. Exit
==============================================
  Enter your choice (1-7):
```

## How it works

1. The numbers are stored in the `numbers` array, either from the keyboard or from `numbers.txt`.
2. A loop visits every element and tests its lowest bit with the `TEST` instruction. If bit 0 is 0 the number is even, otherwise it is odd. This also works for negative numbers because they are stored in two's complement.
3. Each number is copied to `evenArr` or `oddArr`, and the counts and sums are updated in the same loop.
4. The lists and statistics are printed on screen, or written to `results.txt`.

Files contain text, not integers, so the program does both conversions itself:

- **Text to number** (loading): `value = value * 10 + digit` for each digit character
- **Number to text** (saving): repeated division by 10, where each remainder is one digit

## Sample run

With the included `numbers.txt` (`12 7 30 45 -8 19 100 -33 64 51`):

```
All numbers  : +12  +7  +30  +45  -8  +19  +100  -33  +64  +51

Even numbers : +12  +30  -8  +100  +64
Odd numbers  : +7  +45  +19  -33  +51

---------------- STATISTICS ----------------
Total numbers entered : 10

Count of even numbers : 5
Sum of even numbers   : +198
Largest even number   : +100
Smallest even number  : -8

Count of odd numbers  : 5
Sum of odd numbers    : +89
Largest odd number    : +51
Smallest odd number   : -33
```

## Procedures

| Procedure | Job |
| --- | --- |
| `main` | Runs the menu loop and calls the other procedures |
| `ShowMenu` | Prints the title and the menu options |
| `CheckData` | Checks that numbers exist before showing or saving them |
| `InputNumbers` | Reads the numbers from the keyboard into the array |
| `SeparateNumbers` | Copies each number into the even or odd array and updates counts and sums |
| `DisplayArray` | Prints any array on one line |
| `ShowAllNumbers` | Prints the original list |
| `ShowSeparated` | Prints the even list and the odd list |
| `FindMax` | Returns the largest value of an array |
| `FindMin` | Returns the smallest value of an array |
| `ShowStatistics` | Prints count, sum, largest and smallest of each group |
| `LoadFromFile` | Reads `numbers.txt` and converts its text into integers |
| `SaveToFile` | Creates `results.txt` and writes the complete result |
| `WriteStrToFile` | Writes a string to the open file |
| `WriteIntToFile` | Converts an integer to text and writes it to the file |
| `WriteArrayToFile` | Writes a whole array on one line of the file |

## How to run

**Requirements:** Windows, MASM (32-bit), and the Irvine32 library.

1. Clone or download this repository.
2. Assemble and link `EvenOddSeparator.asm` with MASM and the Irvine32 library, using either:
   - Visual Studio with an Irvine32 project, or
   - Visual Studio Code with a MASM/Irvine32 runner extension
3. Run the generated `.exe` from a terminal opened in the folder that contains `numbers.txt`:
   ```
   .\bin\EvenOddSeparator.exe
   ```

**Note:** the program looks for `numbers.txt` in the folder it is run from, and creates `results.txt` in the same folder. Some editor extensions run the program in their own sandbox, where the file options cannot see your real files. If option 2 reports that the file could not be opened, run the `.exe` from a normal terminal as shown above.

## Input file format

`numbers.txt` is a plain text file. Numbers can be separated by spaces, commas or new lines, and can be negative:

```
12 7 30 45 -8 19 100 -33 64 51
```

At most 50 numbers are loaded, from the first 2,000 bytes of the file.

## Files

| File | Purpose |
| --- | --- |
| `EvenOddSeparator.asm` | Complete source code |
| `numbers.txt` | Sample input file |
| `README.md` | This file |

## Authors

- (write names and roll numbers of the group members)
