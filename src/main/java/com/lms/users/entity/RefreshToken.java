package com.lms.users.entity;
import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;
@Entity @Table(name="refresh_tokens")
public class RefreshToken {
 @Id @GeneratedValue(strategy=GenerationType.UUID) private UUID id;
 @ManyToOne(fetch=FetchType.LAZY, optional=false) @JoinColumn(name="profile_id",nullable=false) private Profile profile;
 @Column(name="token_hash",nullable=false,unique=true,length=64) private String tokenHash;
 @Column(name="expires_at",nullable=false) private Instant expiresAt;
 @Column(name="created_at",nullable=false,updatable=false) private Instant createdAt;
 @Column(name="updated_at",nullable=false) private Instant updatedAt;
 @Column(name="revoked_at") private Instant revokedAt;
 protected RefreshToken(){}
 public RefreshToken(Profile profile,String hash,Instant expiresAt){this.profile=profile;this.tokenHash=hash;this.expiresAt=expiresAt;}
 @PrePersist void create(){Instant now=Instant.now();createdAt=now;updatedAt=now;}
 @PreUpdate void update(){updatedAt=Instant.now();}
 public Profile getProfile(){return profile;} public Instant getExpiresAt(){return expiresAt;} public Instant getRevokedAt(){return revokedAt;}
 public void revoke(){revokedAt=Instant.now();} public String getTokenHash(){return tokenHash;}
}
