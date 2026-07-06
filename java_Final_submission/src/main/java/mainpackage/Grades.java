package mainpackage;

// Vathmologia: syndeei enan foititi me ena mathima kai ton vathmo tou
public class Grades {
    private Students student;
    private Courses course;
    private double grade;

    // Getters / setters
    public Students getStudent() {
        return student;
    }

    public void setStudent(Students student) {
        this.student = student;
    }

    public Courses getCourse() {
        return course;
    }

    public void setCourse(Courses course) {
        this.course = course;
    }

    public double getGrade() {
        return grade;
    }

    public void setGrade(double grade) {
        this.grade = grade;
    }
}
