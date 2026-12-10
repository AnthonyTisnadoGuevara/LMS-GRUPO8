package com.lms.common;
import jakarta.persistence.*; import java.time.Instant; import java.util.UUID;
@MappedSuperclass
public abstract class BaseEntity {
 @Id @GeneratedValue(strategy=GenerationType.UUID) protected UUID id;
 @Column(name="created_at",nullable=false,updatable=false) protected Instant createdAt;
 @Column(name="updated_at",nullable=false) protected Instant updatedAt;
 @PrePersist protected void onCreate(){Instant now=Instant.now();createdAt=now;updatedAt=now;}
 @PreUpdate protected void onUpdate(){updatedAt=Instant.now();}
 public UUID getId(){return id;} public Instant getCreatedAt(){return createdAt;} public Instant getUpdatedAt(){return updatedAt;}
}
