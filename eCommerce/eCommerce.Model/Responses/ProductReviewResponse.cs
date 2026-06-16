using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Text;

namespace eCommerce.Model.Responses
{
    public class ProductReviewResponse
    {
        public int Id { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; }
        public int ProductId { get; set; }
        public string ProductName { get; set; }
        public bool IsApproved { get; set; } = false;

        [Required]
        [Range(1, 5)]
        public int Rating { get; set; }

        [MaxLength(1000)]
        public string Comment { get; set; } = string.Empty;
        public decimal ProductPrice { get; set; }
        public DateTime CreatedAt { get; set; }
        public ICollection<AssetResponse> Assets { get; set; } = new List<AssetResponse>();
    }
}
