package com.doan.backend.tools;

import com.doan.backend.firebase.FirebaseAuthService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class SetFirebaseClaims implements CommandLineRunner {
    private final FirebaseAuthService firebaseAuthService;
    
    public SetFirebaseClaims(FirebaseAuthService firebaseAuthService) {
        this.firebaseAuthService = firebaseAuthService;
    }
    
    @Override
    public void run(String... args) {
        if (args.length >= 2) {
            String uid = args[0];
            String role = args[1];
            firebaseAuthService.forceSetRoleClaim(uid, role);
            System.out.println("SUCCESS: Set role=" + role + " for uid=" + uid);
        }
    }
}
