package com.mdm.config;

import com.google.api.client.googleapis.javanet.GoogleNetHttpTransport;
import com.google.api.client.json.gson.GsonFactory;
import com.google.api.services.androidmanagement.v1.AndroidManagement;
import com.google.auth.http.HttpCredentialsAdapter;
import com.google.auth.oauth2.GoogleCredentials;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;

import java.io.InputStream;
import java.io.IOException;
import java.security.GeneralSecurityException;
import java.util.Arrays;

@Configuration
public class GoogleCredentialsConfig {

    @Value("${google.credentials.path:classpath:service-account.json}")
    private String credentialsPath;

    private final ResourceLoader resourceLoader;

    public GoogleCredentialsConfig(ResourceLoader resourceLoader) {
        this.resourceLoader = resourceLoader;
    }

    @Bean
    public AndroidManagement androidManagement() throws IOException, GeneralSecurityException {
        GoogleCredentials credentials = loadCredentials();
        HttpCredentialsAdapter credentialsAdapter = null;
        if (credentials != null) {
            credentialsAdapter = new HttpCredentialsAdapter(credentials.createScoped(Arrays.asList(
                    "https://www.googleapis.com/auth/androidmanagement",
                    "https://www.googleapis.com/auth/cloud-platform"
            )));
        }

        return new AndroidManagement.Builder(
                GoogleNetHttpTransport.newTrustedTransport(),
                GsonFactory.getDefaultInstance(),
                credentialsAdapter)
                .setApplicationName("Android MDM")
                .build();
    }

    private GoogleCredentials loadCredentials() throws IOException {
        Resource resource = resourceLoader.getResource(credentialsPath);
        if (resource.exists()) {
            try (InputStream inputStream = resource.getInputStream()) {
                return GoogleCredentials.fromStream(inputStream);
            } catch (IOException ignored) {
                // Fall through to other providers when configured credentials are invalid.
            }
        }

        ClassPathResource defaultResource = new ClassPathResource("service-account.json");
        if (defaultResource.exists()) {
            try (InputStream inputStream = defaultResource.getInputStream()) {
                return GoogleCredentials.fromStream(inputStream);
            } catch (IOException ignored) {
                // Fall through to other providers when bundled credentials are invalid.
            }
        }

        try {
            return GoogleCredentials.getApplicationDefault();
        } catch (IOException ignored) {
            // Allow local startup without cloud credentials; Android Management calls will fail until configured.
            return null;
        }
    }
}
