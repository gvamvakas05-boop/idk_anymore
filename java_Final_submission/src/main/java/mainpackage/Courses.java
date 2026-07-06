package mainpackage;

// Mathima tou programmatos spoudon: kodikos, titlos, examino kai ypefthynos kathigitis
public class Courses {
    private String courseId;
    private String courseName;
    private int semester;
    private Professors professor;

    // Getters / setters
    public String getCourseId() {
        return courseId;
    }

    public void setCourseId(String courseId) {
        this.courseId = courseId;
    }

    public String getCourseName() {
        return courseName;
    }

    public void setCourseName(String courseName) {
        this.courseName = courseName;
    }

    public int getSemester() {
        return semester;
    }

    public void setSemester(int semester) {
        this.semester = semester;
    }

    public Professors getProfessor() {
        return professor;
    }

    public void setProfessor(Professors professor) {
        this.professor = professor;
    }
}
