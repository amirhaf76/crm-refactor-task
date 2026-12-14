using System;
using System.ComponentModel.DataAnnotations;

namespace CRM.Infrastructure.Models
{
    public class CrmActivity
    {
        [Key]
        public int Id { get; set; }
        
        [Required]
        public string TenantId { get; set; }
        
        [Required]
        public int ContactId { get; set; }
        
        [Required]
        public string RequestKey { get; set; }
        
        public string Title { get; set; }
        
        public DateTime CreatedAt { get; set; }
        
        public DateTime? LastActivityAt { get; set; }
        
        // Navigation property
        public virtual Outbox Outbox { get; set; }
    }
}