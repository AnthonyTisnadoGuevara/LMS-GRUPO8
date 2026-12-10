package com.lms.users.entity;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name="profiles")
public class Profile {
    @Id @GeneratedValue(strategy=GenerationType.UUID) private UUID id;
    @Column(nullable=false, unique=true, length=320) private String email;
    @Column(name="password_hash", nullable=false, length=100) private String passwordHash;
    @Column(name="first_name", nullable=false, length=100) private String firstName;
    @Column(name="last_name", nullable=false, length=100) private String lastName;
    @Column(name="cognito_sub", unique=true, length=100) private String cognitoSub;
    @Enumerated(EnumType.STRING) @Column(nullable=false, length=20) private Role role;
    @Column(nullable=false) private boolean active = true;
    @Column(name="created_at", nullable=false, updatable=false) private Instant createdAt;
    @Column(name="updated_at", nullable=false) private Instant updatedAt;
    protected Profile() {}
    public Profile(String email, String passwordHash, String firstName, String lastName, Role role) {
        this.email=email.trim().toLowerCase(); this.passwordHash=passwordHash; this.firstName=firstName; this.lastName=lastName; this.role=role; this.active=true;
    }
    @PrePersist void onCreate(){ Instant now=Instant.now(); createdAt=now; updatedAt=now; }
    @PreUpdate void onUpdate(){ updatedAt=Instant.now(); }
    public UUID getId(){return id;} public String getEmail(){return email;} public String getPasswordHash(){return passwordHash;}
    public String getFirstName(){return firstName;} public String getLastName(){return lastName;} public Role getRole(){return role;}
    public boolean isActive(){return active;} public void setActive(boolean active){this.active=active;} public void setRole(Role role){this.role=role;}
    public String getCognitoSub(){return cognitoSub;} public void setCognitoSub(String cognitoSub){this.cognitoSub=cognitoSub;}
}
