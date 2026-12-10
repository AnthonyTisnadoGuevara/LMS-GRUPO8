package com.lms.config.database;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.sql.SQLException;
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.jdbc.core.JdbcTemplate;

class DatabaseConnectionFailureTest {
    @Test
    void reportsConnectionFailureThroughSpringWithoutOpeningANetworkConnection() throws Exception {
        DataSource dataSource = mock(DataSource.class);
        when(dataSource.getConnection()).thenThrow(new SQLException("connection-fixture-failure"));

        assertThatThrownBy(() -> new JdbcTemplate(dataSource).queryForObject("SELECT 1", Integer.class))
                .isInstanceOf(DataAccessResourceFailureException.class)
                .hasRootCauseMessage("connection-fixture-failure");
    }
}
