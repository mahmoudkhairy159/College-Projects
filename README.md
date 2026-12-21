# College Projects

These are my academic projects from college coursework. The collection includes a two-part carpooling application, console programs, machine learning experiments and an operating systems simulator.

## Project index

Each title links to setup notes. The directory link opens the source. Run commands from the corresponding project folder.

| Project | Technologies | Directory |
| --- | --- | --- |
| [Fe Sektak carpool mobile app](#fe-sektak-carpool-mobile-app) | Flutter · Dart · http · Google Maps · Geolocator · Pusher | [`fesektak-carpool-mobile/`](./fesektak-carpool-mobile/) |
| [Fe Sektak carpool API](#fe-sektak-carpool-api) | PHP · Laravel 13 · MySQL · Composer · Pusher | [`fesektak-carpool-api/`](./fesektak-carpool-api/) |
| [Bank account manager](#bank-account-manager) | C++ · Visual Studio | [`bank-account-manager/`](./bank-account-manager/) |
| [Library loan manager](#library-loan-manager) | C++ · Visual Studio | [`library-loan-manager/`](./library-loan-manager/) |
| [House votes decision tree](#house-votes-decision-tree) | Python · pandas · scikit-learn · Matplotlib | [`house-votes-decision-tree/`](./house-votes-decision-tree/) |
| [KNN classifier](#knn-classifier) | Python · pandas · NumPy | [`knn-classifier/`](./knn-classifier/) |
| [Disk scheduling simulator](#disk-scheduling-simulator) | Java · JDK · Eclipse | [`disk-scheduling-simulator/`](./disk-scheduling-simulator/) |
| [Matrix operator overloading](#matrix-operator-overloading) | C++ · Code::Blocks | [`matrix-operator-overloading/`](./matrix-operator-overloading/) |
| [Sorting algorithms](#sorting-algorithms) | C++ · Code::Blocks | [`sorting-algorithms/`](./sorting-algorithms/) |
| [Linear and binary search](#linear-and-binary-search) | C++ · Visual Studio | [`linear-and-binary-search/`](./linear-and-binary-search/) |
| [Singly linked list](#singly-linked-list) | C++ · Visual Studio | [`singly-linked-list/`](./singly-linked-list/) |
| [Doubly linked list](#doubly-linked-list) | C++ · Visual Studio | [`doubly-linked-list/`](./doubly-linked-list/) |
| [Array queue](#array-queue) | C++ · Visual Studio | [`array-queue/`](./array-queue/) |
| [Array stack](#array-stack) | C++ · Visual Studio | [`array-stack/`](./array-stack/) |

## Technologies

- **Languages** include C++, Java, Python, PHP, Dart and JavaScript.
- **Frameworks and libraries** include Laravel, Flutter, http, Google Maps, Geolocator, Pusher, pandas, NumPy, SciPy, scikit-learn and Matplotlib.
- **Data storage** includes MySQL for Fe Sektak, local text datasets for the classifiers and in-memory structures for the C++ exercises.
- **Tools** include Visual Studio, Code::Blocks, Eclipse, the JDK, Composer, esbuild, Android Studio and the Flutter SDK.

### Python setup

Use a Python 3 virtual environment for the two classifiers. Both scripts import the following packages.

```sh
python -m pip install pandas numpy scipy matplotlib scikit-learn
```

The projects retain their original layouts and course-era dependencies. The instructions below follow their source and project files. Some require older toolchains.

## Fe Sektak carpool mobile app

Drivers can offer rides and passengers can request them. The app includes profiles, live location tracking, notifications and reviews.

**[Project directory](./fesektak-carpool-mobile/)** · Flutter · Dart · http · Google Maps · Geolocator · Pusher

**Structure** — Start at `lib/main.dart`. Screens, data models and HTTP calls live in `lib/screens/`, `lib/models/` and `lib/api_callers/`. The [screenshot gallery](./fesektak-carpool-mobile/blob/) shows the original flows.

**Run** — Use Flutter 3.50.3 and the [local API](#fe-sektak-carpool-api). Run `flutter pub get`, then `flutter run` on an Android emulator. See the [mobile setup and tests](./fesektak-carpool-mobile/README.md) for Maps, Pusher, device configuration and the integration test.

## Fe Sektak carpool API

The mobile app uses this service to manage accounts, cars and rides. Drivers can respond to passenger requests, and the service handles location updates, notifications and reviews.

**[Project directory](./fesektak-carpool-api/)** · PHP · Laravel 13 · MySQL · Composer · Pusher

**Structure** — Follow endpoints from `routes/api.php` to `app/Http/Controllers/api/`. Database migrations are under `database/migrations/`.

**Run** — Use PHP 8.4 and Composer 2. Run `composer install`, copy `.env.example` to `.env`, then configure an empty MySQL database, mail and Pusher. Run `php artisan key:generate`, `php artisan migrate`, `php artisan storage:link` and `php artisan serve`. See the [API setup and migration instructions](./fesektak-carpool-api/README.md) for existing databases, token authentication and tests.

## Bank account manager

Manage customer accounts in memory. Look up an account by ID, change its details, make deposits or withdrawals, and remove records.

**[Project directory](./bank-account-manager/)** · C++ · Visual Studio

**Structure** — The solution contains a console project. Its `.cpp` file defines the account records, linked list and transaction menu.

**Run** — Open the included `.sln` in Visual Studio with Desktop development with C++ installed. Build the solution and press **Ctrl+F5**.

## Library loan manager

Track books by ISBN, lend and return individual copies, and list outstanding loans.

**[Project directory](./library-loan-manager/)** · C++ · Visual Studio

**Structure** — The console project combines a linked list of books with a queue for copies. See `BooksLinkedList` and `BookCopies` in the project source.

**Run** — Open the included `.sln` in Visual Studio with Desktop development with C++ installed. Build the solution and press **Ctrl+F5**.

## House votes decision tree

Predict party affiliation from 16 congressional votes. The experiment handles missing votes, encodes responses and compares accuracy and tree size across training splits.

**[Project directory](./house-votes-decision-tree/)** · Python · pandas · scikit-learn · Matplotlib

**Structure** — `Decision_Tree.py` reads `house-votes-84.data.txt` and plots the experiment summaries.

**Run** — Install the [Python dependencies](#python-setup), then run `python Decision_Tree.py` in a graphical environment.

## KNN classifier

Classify eight-feature records using Euclidean distance and majority voting. Compare predicted and actual classes and accuracy for k from 1 through 9.

**[Project directory](./knn-classifier/)** · Python · pandas · NumPy

**Structure** — `KNN.py` implements neighbor selection and voting. `TrainData.txt` and `TestData.txt` supply the two datasets.

**Run** — Install the [Python dependencies](#python-setup), then run `python KNN.py`.

## Disk scheduling simulator

Compare disk request order and head movement for FCFS, SSTF, SCAN, C-SCAN, C-LOOK and a custom strategy.

**[Project directory](./disk-scheduling-simulator/)** · Java · JDK · Eclipse

**Structure** — `src/Main.java` sets the request sequence in code and calls six algorithm classes. Editing `queue.txt` does not change this run.

**Run** — With a JDK installed, run `javac -d out src/*.java` then `java -cp out Main`. Alternatively, import the Eclipse project and run `Main`.

## Matrix operator overloading

Explore arithmetic, assignment and stream operators on a matrix template. The console demo takes two 2 × 2 integer matrices.

**[Project directory](./matrix-operator-overloading/)** · C++ · Code::Blocks

**Structure** — `main.cpp` contains the template and input loop. The assignment is in `Problem Description.pdf`.

**Run** — Open the `.cbp` in Code::Blocks with GNU GCC configured and select **Build and run**. Enter four integers per matrix and avoid zero divisors.

## Sorting algorithms

Compare bubble, selection, insertion, shell, quick and merge sort implementations. The active example runs merge sort on five integers.

**[Project directory](./sorting-algorithms/)** · C++ · Code::Blocks

**Structure** — `main.cpp` contains the sorting routines, sample arrays and display helper.

**Run** — Open the `.cbp` in Code::Blocks with GNU GCC configured and select **Build and run**.

## Linear and binary search

Find 6 with a sequential scan and 23 with recursive binary search on a sorted array.

**[Project directory](./linear-and-binary-search/)** · C++ · Visual Studio

**Structure** — The console project places both search functions and their fixed test arrays in a single `.cpp` file.

**Run** — Open the included `.sln` in Visual Studio with Desktop development with C++ installed. Build the solution and press **Ctrl+F5**.

## Singly linked list

Insert and remove nodes at either end or by index, search for a value and display the list.

**[Project directory](./singly-linked-list/)** · C++ · Visual Studio

**Structure** — The console source defines `Node`, `SinglyLinkedList` and the driver in one file.

**Run** — Open the included `.sln` in Visual Studio with Desktop development with C++ installed. Build the solution and press **Ctrl+F5**.

## Doubly linked list

Practice maintaining forward and backward links when inserting or deleting nodes. Search and display operations expose the resulting list.

**[Project directory](./doubly-linked-list/)** · C++ · Visual Studio

**Structure** — The console source contains `Node`, `DoublyLinkedList` and the example driver.

**Run** — Open the included `.sln` in Visual Studio with Desktop development with C++ installed. Build the solution and press **Ctrl+F5**.

## Array queue

Choose a capacity, enqueue and dequeue integers, and inspect the front element. Circular indexing reuses array positions.

**[Project directory](./array-queue/)** · C++ · Visual Studio

**Structure** — The console source combines the `Queue` class and an interactive menu.

**Run** — Open the included `.sln` in Visual Studio with Desktop development with C++ installed. Build the solution and press **Ctrl+F5**.

## Array stack

Choose a capacity and explore last-in, first-out behavior with push, pop, peek, size and display operations.

**[Project directory](./array-stack/)** · C++ · Visual Studio

**Structure** — The console source contains the array-backed `Stack` class and menu.

**Run** — Open the included `.sln` in Visual Studio with Desktop development with C++ installed. Build the solution and press **Ctrl+F5**.
