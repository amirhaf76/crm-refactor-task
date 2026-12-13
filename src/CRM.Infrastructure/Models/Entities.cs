using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace CRM.Infrastructure.Models
{
    public class CrmActivity
    {
        [Key]
        public int Id { get; set; }
        
        [Required]
        public string TenantId { get; set; }
        
        [Required]
        public string RequestKey { get; set; }
        
        public string Description { get; set; }
        
        public DateTime CreatedAt { get; set; }
        
        public DateTime? LastActivityAt { get; set; }

        // Navigation property
        public virtual Outbox Outbox { get; set; }
    }

    public class Outbox
    {
        [Key]
        public int Id { get; set; }
        
        public int CrmActivityId { get; set; }
        
        [Required]
        public string MessageType { get; set; } // e.g., "Webhook", "Notification"
        
        public string Payload { get; set; }
        
        public DateTime CreatedAt { get; set; }
        
        public bool IsProcessed { get; set; }
        
        public int RetryCount { get; set; }

        [ForeignKey("CrmActivityId")]
        public virtual CrmActivity CrmActivity { get; set; }
    }

    public class NotificationTracking
    {
        [Key]
        public int Id { get; set; }
        
        [Required]
        public int CrmActivityId { get; set; }
        
        public string MessageId { get; set; } // Provider specific ID
        
        public string Status { get; set; } // e.g., "Pending", "Sent", "Failed"
        
        public DateTime? LastProcessedAt { get; set; }
        
        public string ErrorMessage { get; set; }

        [ForeignKey("CrmActivityId")]
        public virtual CrmActivity CrmActivity { get; set; }
    }

    // This entity is for updating the contact's last activity
    public class Contact
    {
        [Key]
        public int Id { get; set; }
        
        public string TenantId { get; set; }
        
        public DateTime LastActivityAt { get; set; }
    }
}
