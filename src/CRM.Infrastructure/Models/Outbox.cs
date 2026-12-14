using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace CRM.Infrastructure.Models
{
    public class Outbox
    {
        [Key]
        public int Id { get; set; }
        
        public int CrmActivityId { get; set; }
        
        [Required]
        public string MessageType { get; set; } // e.g., "Webhook", "Notification"
        
        public string Payload { get; set; }
        
        public DateTime CreatedAt { get; set; }
        
        public string Status { get; set; } // e.g., "Pending", "Processing", "Completed", "Failed"
        
        public int RetryCount { get; set; }
        
        public bool IsProcessed { get; set; } // Added for logic consistency
        
        public DateTime? LockedUntil { get; set; }
        
        [ForeignKey("CrmActivityId")]
        public virtual CrmActivity CrmActivity { get; set; }
    }
}