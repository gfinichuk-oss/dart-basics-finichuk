# UML-діаграма системи управління університетом

Діаграма класів (Mermaid - GitHub показує її як малюнок).

```mermaid
classDiagram
    direction LR

    class Person {
        <<abstract>>
        +String id
        +String firstName
        +String lastName
        +DateTime birthDate
        +String fullName
        +int age
        +String role*
        +ageOn(DateTime date) int
        +describe() String
    }

    class Student {
        +int year
        +List~String~ enrolledCourses
        +Map~String,double~ grades
        +List~String~ skills
        +double gpa
        +GradeLevel level
        +String role
        +enrollInCourse(String courseId) void
        +addGrade(String courseId, double grade) void
        +addSkill(String skill) void
        +getPassedCourses() List~String~
        +toJson() Map
        +fromJson(Map json) Student$
    }

    class Professor {
        +String department
        +double salary
        +List~String~ taughtCourses
        +String role
        +assignCourse(String courseId) void
        +teaches(String courseId) bool
    }

    class Course {
        +String id
        +String name
        +String description
        +int credits
        +String instructor
        +List~String~ prerequisites
        +hasPrerequisites() bool
        +canStudentEnroll(Student student) bool
    }

    class University {
        +String name
        +List~Student~ students
        +List~Professor~ professors
        +List~Course~ courses
        +addStudent(Student s) void
        +removeStudent(String id) bool
        +findStudentById(String id) Student?
        +updateStudent(Student s) bool
        +enrollStudent(String studentId, String courseId) void
        +getStudentsByCourse(String courseId) List~Student~
        +getAvailableCoursesForStudent(String id) List~Course~
        +generateStatistics() Map
    }

    class GradeLevel {
        <<enumeration>>
        excellent
        good
        satisfactory
        fail
        +fromScore(double score) GradeLevel$
    }

    class DataProcessor {
        <<utility>>
        +filterEvenNumbers(List~int~) List~int~$
        +countWords(String) Map$
        +sortStudentsByGPA(List~Student~) List$
        +getUniqueSkills(List~Student~) Set$
        +findCommonCourses(List~Student~) Set$
        +groupStudentsByYear(List~Student~) Map$
        +calculateAverageGradesByCourse(List~Student~) Map$
        +generateReport(University) List$
    }

    Person <|-- Student : extends
    Person <|-- Professor : extends
    University "1" o-- "*" Student : містить
    University "1" o-- "*" Professor : містить
    University "1" o-- "*" Course : містить
    Course ..> Student : перевіряє prerequisites
    Student ..> GradeLevel : level
    DataProcessor ..> Student : обробляє
    DataProcessor ..> University : звіт
```

## Ключові ідеї

- **Inheritance**: `Student` і `Professor` успадковують `Person`.
- **Polymorphism**: абстрактний getter `role` кожен підклас реалізує по-своєму, а `Person.describe()` працює з будь-яким підкласом (див. `bin/task3_classes.dart`, розділ «Поліморфізм»).
- **Encapsulation**: колекції у `Student`, `Professor`, `University` приватні, назовні віддаються незмінні копії (`List.unmodifiable`).
- **Business logic**: `University.enrollStudent` записує студента лише після виконання prerequisites курсу.
