package com.wms.transaction.utility;

import org.junit.jupiter.api.Test;

import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class ApiResponseUtilTest {

    @Test
    void success_WithAllParameters() {
        // Arrange
        String data = "Test Data";
        String messageCode = "SUCCESS_CODE";
        String message = "Operation successful";

        // Act
        ResponseWrapper<String> response = ApiResponseUtil.success(data, messageCode, message);

        // Assert
        assertNotNull(response);
        assertTrue(response.isSuccess());
        assertEquals(data, response.getData());
        assertNotNull(response.getMessages());
        assertEquals(1, response.getMessages().size());
        assertEquals(message, response.getMessages().get(0));
        assertNotNull(response.getMessageCodes());
        assertEquals(1, response.getMessageCodes().size());
        assertEquals(messageCode, response.getMessageCodes().get(0));
    }

    @Test
    void success_WithNullMessage() {
        // Arrange
        String data = "Test Data";
        String messageCode = "SUCCESS_CODE";

        // Act
        ResponseWrapper<String> response = ApiResponseUtil.success(data, messageCode, null);

        // Assert
        assertNotNull(response);
        assertTrue(response.isSuccess());
        assertEquals(data, response.getData());
        assertNull(response.getMessages());
        assertNotNull(response.getMessageCodes());
    }

    @Test
    void success_WithNullMessageCode() {
        // Arrange
        String data = "Test Data";
        String message = "Operation successful";

        // Act
        ResponseWrapper<String> response = ApiResponseUtil.success(data, null, message);

        // Assert
        assertNotNull(response);
        assertTrue(response.isSuccess());
        assertEquals(data, response.getData());
        assertNotNull(response.getMessages());
        assertNull(response.getMessageCodes());
    }

    @Test
    void success_WithNullData() {
        // Arrange
        String messageCode = "SUCCESS_CODE";
        String message = "Operation successful";

        // Act
        ResponseWrapper<String> response = ApiResponseUtil.success(null, messageCode, message);

        // Assert
        assertNotNull(response);
        assertTrue(response.isSuccess());
        assertNull(response.getData());
        assertNotNull(response.getMessages());
        assertNotNull(response.getMessageCodes());
    }

    @Test
    void success_WithComplexData() {
        // Arrange
        List<String> data = Arrays.asList("Item1", "Item2", "Item3");
        String messageCode = "LIST_SUCCESS";
        String message = "List retrieved successfully";

        // Act
        ResponseWrapper<List<String>> response = ApiResponseUtil.success(data, messageCode, message);

        // Assert
        assertNotNull(response);
        assertTrue(response.isSuccess());
        assertEquals(3, response.getData().size());
        assertEquals("Item1", response.getData().get(0));
    }

    @Test
    void error_WithAllParameters() {
        // Arrange
        String code = "ERROR_CODE";
        String message = "Operation failed";

        // Act
        ResponseWrapper<Void> response = ApiResponseUtil.error(code, message);

        // Assert
        assertNotNull(response);
        assertFalse(response.isSuccess());
        assertNull(response.getData());
        assertNotNull(response.getMessages());
        assertEquals(1, response.getMessages().size());
        assertEquals(message, response.getMessages().get(0));
        assertNotNull(response.getMessageCodes());
        assertEquals(1, response.getMessageCodes().size());
        assertEquals(code, response.getMessageCodes().get(0));
    }

    @Test
    void error_WithNullMessage() {
        // Arrange
        String code = "ERROR_CODE";

        // Act
        ResponseWrapper<Void> response = ApiResponseUtil.error(code, null);

        // Assert
        assertNotNull(response);
        assertFalse(response.isSuccess());
        assertNull(response.getData());
        assertNull(response.getMessages());
        assertNotNull(response.getMessageCodes());
    }

    @Test
    void error_WithNullCode() {
        // Arrange
        String message = "Operation failed";

        // Act
        ResponseWrapper<Void> response = ApiResponseUtil.error(null, message);

        // Assert
        assertNotNull(response);
        assertFalse(response.isSuccess());
        assertNull(response.getData());
        assertNotNull(response.getMessages());
        assertNull(response.getMessageCodes());
    }

    @Test
    void error_WithBothNull() {
        // Act
        ResponseWrapper<Void> response = ApiResponseUtil.error(null, null);

        // Assert
        assertNotNull(response);
        assertFalse(response.isSuccess());
        assertNull(response.getData());
        assertNull(response.getMessages());
        assertNull(response.getMessageCodes());
    }

    @Test
    void validationMessages_WithMultipleMessages() {
        // Arrange
        List<String> messages = Arrays.asList(
                "Field 'name' is required",
                "Field 'email' must be valid",
                "Field 'age' must be positive"
        );

        // Act
        ResponseWrapper<Void> response = ApiResponseUtil.validationMessages(messages);

        // Assert
        assertNotNull(response);
        assertFalse(response.isSuccess());
        assertNull(response.getData());
        assertNotNull(response.getMessages());
        assertEquals(3, response.getMessages().size());
        assertEquals("Field 'name' is required", response.getMessages().get(0));
        assertEquals("Field 'email' must be valid", response.getMessages().get(1));
        assertEquals("Field 'age' must be positive", response.getMessages().get(2));
        assertNotNull(response.getMessageCodes());
        assertEquals(1, response.getMessageCodes().size());
        assertEquals("VALIDATION_FAILED", response.getMessageCodes().get(0));
    }

    @Test
    void validationMessages_WithSingleMessage() {
        // Arrange
        List<String> messages = Arrays.asList("Field 'name' is required");

        // Act
        ResponseWrapper<Void> response = ApiResponseUtil.validationMessages(messages);

        // Assert
        assertNotNull(response);
        assertFalse(response.isSuccess());
        assertNull(response.getData());
        assertNotNull(response.getMessages());
        assertEquals(1, response.getMessages().size());
        assertEquals("Field 'name' is required", response.getMessages().get(0));
    }

    @Test
    void validationMessages_WithEmptyList() {
        // Arrange
        List<String> messages = Arrays.asList();

        // Act
        ResponseWrapper<Void> response = ApiResponseUtil.validationMessages(messages);

        // Assert
        assertNotNull(response);
        assertFalse(response.isSuccess());
        assertNull(response.getData());
        assertNotNull(response.getMessages());
        assertTrue(response.getMessages().isEmpty());
        assertNotNull(response.getMessageCodes());
        assertEquals("VALIDATION_FAILED", response.getMessageCodes().get(0));
    }
}
