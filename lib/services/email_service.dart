import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'dart:math';
import '../config/email_config.dart';

class EmailService {
  static final EmailService instance = EmailService._init();
  EmailService._init();

  String generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  Future<bool> sendOTP(String recipientEmail, String otp) async {
    try {
      final smtpServer = gmail(EmailConfig.senderEmail, EmailConfig.senderPassword);

      final message = Message()
        ..from = Address(EmailConfig.senderEmail, EmailConfig.senderName)
        ..recipients.add(recipientEmail)
        ..subject = 'Your Stash Verification Code'
        ..html = '''
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
            <div style="background: linear-gradient(135deg, #4FB9AF 0%, #025043 100%); padding: 30px; border-radius: 10px; text-align: center;">
              <h1 style="color: white; margin: 0;">Stash</h1>
              <p style="color: white; margin: 10px 0 0 0;">Personal Finance Tracker</p>
            </div>
            
            <div style="padding: 30px; background: #f9f9f9; border-radius: 10px; margin-top: 20px;">
              <h2 style="color: #025043; margin-top: 0;">Email Verification</h2>
              <p style="color: #333; font-size: 16px;">Thank you for signing up! Please use the verification code below to complete your registration:</p>
              
              <div style="background: white; border: 2px dashed #4FB9AF; border-radius: 10px; padding: 20px; text-align: center; margin: 20px 0;">
                <h1 style="color: #025043; letter-spacing: 10px; font-size: 36px; margin: 0;">$otp</h1>
              </div>
              
              <p style="color: #666; font-size: 14px;">This code will expire in 10 minutes.</p>
              <p style="color: #666; font-size: 14px;">If you didn't request this code, please ignore this email.</p>
            </div>
            
            <div style="text-align: center; margin-top: 20px; color: #999; font-size: 12px;">
              <p>© 2024 Stash. All rights reserved.</p>
            </div>
          </div>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending email: $e');
      return false;
    }
  }

  Future<bool> sendLoginAlert(String recipientEmail, String userName) async {
    try {
      final smtpServer = gmail(EmailConfig.senderEmail, EmailConfig.senderPassword);
      final now = DateTime.now();
      final formattedDate = '${now.day}/${now.month}/${now.year}';
      final formattedTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final message = Message()
        ..from = Address(EmailConfig.senderEmail, EmailConfig.senderName)
        ..recipients.add(recipientEmail)
        ..subject = 'New Login to Your Stash Account'
        ..html = '''
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
            <div style="background: linear-gradient(135deg, #4FB9AF 0%, #025043 100%); padding: 30px; border-radius: 10px; text-align: center;">
              <h1 style="color: white; margin: 0;">Stash</h1>
              <p style="color: white; margin: 10px 0 0 0;">Personal Finance Tracker</p>
            </div>
            
            <div style="padding: 30px; background: #f9f9f9; border-radius: 10px; margin-top: 20px;">
              <h2 style="color: #025043; margin-top: 0;">🔐 New Login Detected</h2>
              <p style="color: #333; font-size: 16px;">Hi $userName,</p>
              <p style="color: #333; font-size: 16px;">We detected a new login to your Stash account.</p>
              
              <div style="background: white; border-left: 4px solid #4FB9AF; border-radius: 5px; padding: 20px; margin: 20px 0;">
                <p style="margin: 8px 0; color: #333;"><strong>Date:</strong> $formattedDate</p>
                <p style="margin: 8px 0; color: #333;"><strong>Time:</strong> $formattedTime</p>
                <p style="margin: 8px 0; color: #333;"><strong>Device:</strong> Mobile/Desktop</p>
              </div>
              
              <p style="color: #666; font-size: 14px;">If this was you, you can safely ignore this email.</p>
              <p style="color: #666; font-size: 14px;">If you didn't login, please change your password immediately and enable two-factor authentication in your security settings.</p>
            </div>
            
            <div style="text-align: center; margin-top: 20px; color: #999; font-size: 12px;">
              <p>© 2024 Stash. All rights reserved.</p>
            </div>
          </div>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending login alert email: $e');
      return false;
    }
  }

  Future<bool> sendOtpEmail(String recipientEmail, String otp) async {
    try {
      final smtpServer = gmail(EmailConfig.senderEmail, EmailConfig.senderPassword);

      final message = Message()
        ..from = Address(EmailConfig.senderEmail, EmailConfig.senderName)
        ..recipients.add(recipientEmail)
        ..subject = 'Password Reset Code - Stash'
        ..html = '''
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
            <div style="background: linear-gradient(135deg, #4FB9AF 0%, #025043 100%); padding: 30px; border-radius: 10px; text-align: center;">
              <h1 style="color: white; margin: 0;">Stash</h1>
              <p style="color: white; margin: 10px 0 0 0;">Personal Finance Tracker</p>
            </div>
            
            <div style="padding: 30px; background: #f9f9f9; border-radius: 10px; margin-top: 20px;">
              <h2 style="color: #025043; margin-top: 0;">Password Reset Request</h2>
              <p style="color: #333; font-size: 16px;">You requested to reset your password. Please use the code below:</p>
              
              <div style="background: white; border: 2px dashed #4FB9AF; border-radius: 10px; padding: 20px; text-align: center; margin: 20px 0;">
                <h1 style="color: #025043; letter-spacing: 10px; font-size: 36px; margin: 0;">${otp}</h1>
              </div>
              
              <p style="color: #666; font-size: 14px;">This code will expire in 10 minutes.</p>
              <p style="color: #666; font-size: 14px;">If you didn't request a password reset, please ignore this email and your password will remain unchanged.</p>
            </div>
            
            <div style="text-align: center; margin-top: 20px; color: #999; font-size: 12px;">
              <p>© 2024 Stash. All rights reserved.</p>
            </div>
          </div>
        ''';

      await send(message, smtpServer);
      return true;
    } catch (e) {
      print('Error sending OTP email: $e');
      return false;
    }
  }
}
