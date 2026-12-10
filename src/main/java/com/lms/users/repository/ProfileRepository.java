package com.lms.users.repository;
import com.lms.users.entity.Profile;
import org.springframework.data.jpa.repository.JpaRepository; import org.springframework.data.domain.Page; import org.springframework.data.domain.Pageable;
import java.util.Optional; import java.util.UUID;
public interface ProfileRepository extends JpaRepository<Profile,UUID> { Optional<Profile> findByEmailIgnoreCase(String email); Optional<Profile> findByCognitoSub(String cognitoSub); boolean existsByEmailIgnoreCase(String email); long countByRole(com.lms.users.entity.Role role); Page<Profile> findAllByRole(com.lms.users.entity.Role role,Pageable pageable); }
