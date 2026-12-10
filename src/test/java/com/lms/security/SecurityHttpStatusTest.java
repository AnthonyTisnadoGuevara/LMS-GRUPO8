package com.lms.security;

import com.lms.users.UserController;
import com.lms.users.repository.ProfileRepository;
import com.lms.users.service.UserService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;

import static org.mockito.Mockito.when;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(UserController.class)
@Import(com.lms.config.SecurityConfig.class)
class SecurityHttpStatusTest {
    @Autowired MockMvc mvc;
    @MockitoBean UserService users;
    @MockitoBean JwtService jwt;
    @MockitoBean ProfileRepository profiles;

    @Test
    void unauthenticatedRequestReturns401() throws Exception {
        mvc.perform(get("/api/v1/users")).andExpect(status().isUnauthorized());
    }

    @Test
    @WithMockUser(roles = "TEACHER")
    void authenticatedUserWithoutRequiredRoleReturns403() throws Exception {
        mvc.perform(get("/api/v1/users")).andExpect(status().isForbidden());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    void administratorCanReachUsersEndpoint() throws Exception {
        when(users.list()).thenReturn(java.util.List.of());
        mvc.perform(get("/api/v1/users")).andExpect(status().isOk());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    void unknownAuthenticatedRouteReturns404() throws Exception {
        mvc.perform(get("/api/v1/route-that-does-not-exist")).andExpect(status().isNotFound());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    void invalidCreateRequestReturns400() throws Exception {
        mvc.perform(post("/api/v1/users").contentType(APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest());
    }
}
