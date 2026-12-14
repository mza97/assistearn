---
title: API REST avec Spring Boot
labels: [Java, Spring Boot, Backend]
---

# API REST avec Java et Spring Boot

Spring Boot simplifie la création d'API REST grâce à l'auto-configuration et aux annotations dédiées du module **Spring Web**.

## 1. Créer un contrôleur REST

L'annotation `@RestController` combine `@Controller` et `@ResponseBody`, sérialisant automatiquement les objets Java en JSON via Jackson.

```java
package com.assistearn.courses.api;

import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/courses")
public class CourseController {

    private final CourseService courseService;

    public CourseController(CourseService courseService) {
        this.courseService = courseService;
    }

    @GetMapping
    public ResponseEntity<List<CourseDto>> listCourses() {
        return ResponseEntity.ok(courseService.findAll());
    }

    @GetMapping("/{id}")
    public ResponseEntity<CourseDto> getCourse(@PathVariable String id) {
        return courseService.findById(id)
                .map(ResponseEntity::ok)
                .orElseGet(() -> ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<CourseDto> createCourse(@RequestBody CreateCourseRequest request) {
        CourseDto created = courseService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }
}
```

## 2. Points clés à retenir

- Privilégier **l'injection de dépendances par constructeur** plutôt que `@Autowired` sur les champs.
- Séparer les **DTO** exposés par l'API des entités JPA internes.
- Utiliser des codes HTTP explicites (`200 OK`, `201 Created`, `404 Not Found`).
