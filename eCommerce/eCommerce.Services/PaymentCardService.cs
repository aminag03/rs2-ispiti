using Azure;
using eCommerce.Model.Exceptions;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using eCommerce.Services.Migrations;
using eCommerce.Services.ProductStateMachine;
using FluentValidation;
using FluentValidation.Results;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class PaymentCardService : BaseCRUDService<PaymentCardIB220188, PaymentCardResponse, PaymentCardSearchObject, PaymentCardUpsertRequest, PaymentCardUpsertRequest>, IPaymentCardService
    {
        ECommerceDbContext _dbContext;

        public PaymentCardService(ECommerceDbContext dbContext, MapsterMapper.IMapper mapper, IValidator<PaymentCardUpsertRequest> upsertValidator) : base(dbContext, mapper, upsertValidator, upsertValidator)
        {
            _dbContext = dbContext;
        }

        protected override async Task<IQueryable<PaymentCardIB220188>> IncludeRelatedEntitiesAsync(PaymentCardSearchObject? search, IQueryable<PaymentCardIB220188> query = null)
        {
            return query.Include(x => x.User);
        }

        protected override IEnumerable<PaymentCardIB220188> ApplyFilters(IEnumerable<PaymentCardIB220188> query, PaymentCardSearchObject? search)
        {
            if (search != null)
            {
                if (search.UserId.HasValue)
                {
                    query = query.Where(c => c.UserId == search.UserId);
                }
            }

            return query;
        }

        public override async Task<PaymentCardResponse> InsertAsync(PaymentCardUpsertRequest request)
        {
            var validationResult = await _insertValidator.ValidateAsync(request);
            if (validationResult.IsValid == false)
            {
                var errors = validationResult.Errors.Select(e => _mapper.Map<ValidationFailure>(e));
                throw new FluentValidation.ValidationException(errors);
            }

            var entity = MapInsertRequestToEntity(request);

            // Set the Id property
            var entityType = entity.GetType();
            var idProperty = entityType.GetProperty("Id");
            //idProperty?.SetValue(entity, GenerateNewId());

            // Set CreatedAt if exists
            var createdAtProperty = entityType.GetProperty("CreatedAt");
            if (createdAtProperty?.CanWrite == true)
            {
                createdAtProperty.SetValue(entity, DateTime.UtcNow);
            }

            var user = await _dbContext.Users.Where(x => x.Id == request.UserId).FirstOrDefaultAsync();
            if (user == null)
            {
                throw new ClinetException("User with this UserId doesn't exist");
            }

            this._dbContext.Set<PaymentCardIB220188>().Add(entity);
            await this._dbContext.SaveChangesAsync();

            return await Task.FromResult(_mapper.Map<PaymentCardResponse>(entity));
        }

        /// <summary>
        /// Updates an existing entity in the data source.
        /// </summary>
        public override async Task<PaymentCardResponse> UpdateAsync(int id, PaymentCardUpsertRequest request)
        {
            var validationResult = await _updateValidator.ValidateAsync(request);
            if (validationResult.IsValid == false)
            {
                var errors = validationResult.Errors.Select(e => _mapper.Map<ValidationFailure>(e));
                throw new FluentValidation.ValidationException(errors);
            }


            var entity = this._dbContext.Set<PaymentCardIB220188>().Find(id);

            if (entity == null)
                throw new KeyNotFoundException($"{typeof(PaymentCardIB220188).Name} with id {id} not found.");

            var user = await _dbContext.Users.Where(x => x.Id == request.UserId).FirstOrDefaultAsync();
            if (user == null)
            {
                throw new ClinetException("User with this UserId doesn't exist");
            }

            MapUpdateRequestToEntity(request, entity);

            // Update the UpdatedAt timestamp
            var updatedAtProperty = entity.GetType().GetProperty("UpdatedAt");
            if (updatedAtProperty?.CanWrite == true)
            {
                updatedAtProperty.SetValue(entity, DateTime.UtcNow);
            }

            await this._dbContext.SaveChangesAsync();

            return await Task.FromResult(_mapper.Map<PaymentCardResponse>(entity));
        }
    }
}
